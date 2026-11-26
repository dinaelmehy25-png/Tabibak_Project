 import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../notifications/cubit/notifications_cubit.dart';
import '../../../notifications/models/notification_model.dart';
import '../../models/booking_approval_model.dart';

part 'booking_approval_state.dart';

/// شاشة تأكيد حجز الكاش: طلبات الانتظار كلها هنا بدل setState.
/// الطلبات متخزنة في Hive (box المواعيد)، فاللي اتقبل/اترفض مبيرجعش
/// بفتح الشاشة من جديد. لما الـ API يتوصل، بنبدّل Hive بـ Dio هنا بس.
class BookingApprovalCubit extends Cubit<BookingApprovalState> {
  BookingApprovalCubit() : super(const BookingApprovalInitial());

  static const _days = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];

  // موعد الطلبات: بكرة (بيتحسب من تاريخ النهارده)
  static String get _tomorrow {
    final d = DateTime.now().add(const Duration(days: 1));
    return 'غداً - ${_days[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
  }

  Future<void> load() async {
    emit(const BookingApprovalLoading());
    try {
      // بيانات تجريبية لو لسه مفيش طلبات متخزنة (تتشال لما الـ backend يجهز)
      var requests = BookingApprovalModel.load();
      if (requests == null) {
        requests = BookingApprovalModel.sample();
        await BookingApprovalModel.saveAll(requests);
      }
      emit(BookingApprovalLoaded(requests: requests, tomorrow: _tomorrow));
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

  // إشعار للمريض (نفس قايمة شاشة إشعارات المريض)
  Future<void> _notifyPatient(BookingApprovalModel r, {required bool accepted}) =>
      NotificationsCubit.addTo(
        'patient:me',
        NotificationModel(
          id: 'booking-${r.id}-${DateTime.now().millisecondsSinceEpoch}',
          kind: accepted ? NotificationKind.appointmentConfirmed : NotificationKind.general,
          title: accepted ? 'تم تأكيد موعدك' : 'تعذر تأكيد موعدك',
          body: accepted
              ? 'تم تأكيد حجزك (${r.type}) $_tomorrow الساعة ${r.time}.'
              : 'نعتذر، لم نتمكن من تأكيد حجزك. يمكنك اختيار موعد آخر.',
          createdAt: DateTime.now(),
        ),
      );

  /// قبول طلب واحد وتأكيد موعده.
  Future<String> accept(int id) async {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return 'تعذر تحميل الطلبات';
    final rest = _requests.where((x) => x.id != id).toList();
    await BookingApprovalModel.saveAll(rest);
    await _notifyPatient(r, accepted: true);
    _emit(rest);
    return 'تم تأكيد موعد ${r.name} وإرسال إشعار له';
  }

  /// قبول كل الطلبات المعروضة بنقرة واحدة.
  Future<String> acceptAll() async {
    final shown = _requests;
    if (shown.isEmpty) return 'لا توجد طلبات';
    await BookingApprovalModel.saveAll(const []);
    for (final r in shown) {
      await _notifyPatient(r, accepted: true);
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

  /// إعادة تحميل الطلبات التجريبية (زرار حالة «مفيش طلبات»).
  Future<void> reseed() async {
    final seed = BookingApprovalModel.sample();
    await BookingApprovalModel.saveAll(seed);
    _emit(seed);
  }
}
