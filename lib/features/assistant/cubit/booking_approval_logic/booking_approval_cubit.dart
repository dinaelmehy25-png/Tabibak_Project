  import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../notifications/cubit/notifications_cubit.dart';
import '../../../notifications/models/notification_model.dart';
import '../../models/booking_approval_model.dart';

part 'booking_approval_state.dart';

/// شاشة تأكيد حجز الكاش: طلبات الانتظار كلها هنا بدل setState.
/// الطلبات متخزنة في Firestore وHive كاش منها، فاللي اتقبل/اترفض مبيرجعش،
/// وأي طلب جديد من جهاز تاني يظهر هنا لحظيًا عن طريق الـ watch.
class BookingApprovalCubit extends Cubit<BookingApprovalState> {
  BookingApprovalCubit() : super(const BookingApprovalInitial());

  StreamSubscription<dynamic>? _sub;

  static const _days = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];

  // موعد الطلبات: بكرة (بيتحسب من تاريخ النهارده)
  static String get _tomorrow {
    final d = DateTime.now().add(const Duration(days: 1));
    return 'غداً - ${_days[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
  }

  Future<void> load() async {
    emit(const BookingApprovalLoading());
    try {
      final requests = BookingApprovalModel.load() ?? const [];
      emit(BookingApprovalLoaded(requests: requests, tomorrow: _tomorrow));
      // أي طلب جديد (من جهاز المريض مثلاً عن طريق المزامنة) يظهر لوحده
      _sub ??= HiveService.box(HiveService.appointments)
          .watch(key: 'cash_approval_requests')
          .listen((_) {
        if (!isClosed) _emit(BookingApprovalModel.load() ?? const []);
      });
    } catch (_) {
      emit(const BookingApprovalFailure('تعذر تحميل طلبات الحجز'));
    }
  }

  void _emit(List<BookingApprovalModel> requests) {
    if (isClosed) return;
    emit(BookingApprovalLoaded(requests: requests, tomorrow: _tomorrow));
  }

  List<BookingApprovalModel> get _requests {
    final s = state;
    return s is BookingApprovalLoaded ? s.requests : const [];
  }

  // ───────────── الإجراءات (بترجّع رسالة تتعرض للمستخدم) ─────────────

  // إشعار للمريض (نفس قايمة شاشة إشعارات المريض).
  /// [data] بيحمل appointmentId (وqueueNumber عند القبول) — جهاز المريض
  /// بيأكد/يلغي الموعد منه ويحرر قفل المعاد.
  Future<void> _notifyPatient(BookingApprovalModel r,
          {required bool accepted, int? queueNumber}) =>
      NotificationsCubit.addTo(
        'patient:me',
        NotificationModel(
          id: 'booking-${r.id}-${DateTime.now().millisecondsSinceEpoch}',
          kind: accepted
              ? NotificationKind.appointmentConfirmed
              : NotificationKind.general,
          title: accepted ? 'تم تأكيد موعدك' : 'تعذر تأكيد موعدك',
          body: accepted
              ? 'تم تأكيد حجزك (${r.type}) ${r.date ?? _tomorrow} الساعة ${r.time}.'
              : 'نعتذر، لم نتمكن من تأكيد حجزك. يمكنك اختيار موعد آخر.',
          createdAt: DateTime.now(),
          data: {
            'appointmentId': r.appointmentId,
            'doctorName': r.doctorName,
            'date': r.date,
            'time': r.time,
            if (queueNumber != null) 'queueNumber': queueNumber,
            if (!accepted) 'rejected': true,
          },
        ),
      );

  /// قبول طلب واحد وتأكيد موعده: المريض يدخل الطابور المشترك (كاش)،
  /// والإشعار بيأكد الموعد على جهازه برقم الطابور.
  Future<String> accept(int id) async {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return 'تعذر تحميل الطلبات';
    final rest = _requests.where((x) => x.id != id).toList();
    await BookingApprovalModel.saveAll(rest);
    final number = await ClinicSyncService.enqueuePatientRemote(
      patientName: r.name,
      payment: 'cash',
      visitType: r.type,
      fee: r.price,
      doctorKey: ClinicSyncService.queueDoctorKey(r.doctorId),
      dateIso: r.dateIso,
    );
    await _notifyPatient(r, accepted: true, queueNumber: number);
    _emit(rest);
    return 'تم تأكيد موعد ${r.name} وإرسال إشعار له';
  }

  /// قبول كل الطلبات المعروضة بنقرة واحدة.
  Future<String> acceptAll() async {
    final shown = _requests;
    if (shown.isEmpty) return 'لا توجد طلبات';
    await BookingApprovalModel.saveAll(const []);
    for (final r in shown) {
      final number = await ClinicSyncService.enqueuePatientRemote(
        patientName: r.name,
        payment: 'cash',
        visitType: r.type,
        fee: r.price,
        doctorKey: ClinicSyncService.queueDoctorKey(r.doctorId),
        dateIso: r.dateIso,
      );
      await _notifyPatient(r, accepted: true, queueNumber: number);
    }
    _emit(const []);
    return 'تم قبول ${shown.length} طلبات وتأكيد مواعيدها';
  }

  /// رفض طلب (بعد ما المستخدم يختار السبب ويرسل الاعتذار من الشيت).
  Future<String> reject(int id) async {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return 'تعذر تحميل الطلبات';
    final rest = _requests.where((x) => x.id != id).toList();
    await BookingApprovalModel.saveAll(rest);
    await _notifyPatient(r, accepted: false);
    _emit(rest);
    return 'أُرسل الاعتذار إلى ${r.name}';
  }

  /// إعادة تحميل الطلبات من المخزن (زرار حالة «مفيش طلبات»).
  Future<void> reseed() async {
    _emit(BookingApprovalModel.load() ?? const []);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}