    import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../notifications/cubit/notifications_cubit.dart';
import '../../../notifications/models/notification_model.dart';
import '../../../patient/models/published_doctors_model.dart';
import '../../models/booking_approval_model.dart';
import '../../models/queue_control_model.dart';
import '../../../../core/localization/locale_cubit.dart';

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

  /// تنسيق تاريخ الموعد ISO (yyyy-MM-dd) لعرضه في كارت الطلب:
  /// «الجمعة 04 ديسمبر 2026». مفيش أي حساب لبكرة هنا — بنعرض تاريخ الطلب نفسه.
  /// لو مفيش ISO (طلب قديم) بنرجع fallback (r.date)، ولو مفيش حاجة '' .
  static String dateLabel(String? iso, {String? fallback}) {
    final raw = (iso ?? '').trim();
    final d = raw.isEmpty ? null : DateTime.tryParse(raw);
    if (d == null) return (fallback ?? '').trim();
    return '${_days[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')} '
        '${_months[d.month - 1]} ${d.year}';
  }

  // موعد الطلبات: بكرة (بيتحسب من تاريخ النهارده)
  static String get _tomorrow {
    final d = DateTime.now().add(const Duration(days: 1));
    return 'غداً - ${_days[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';
  }

  /// الطلبات اللي تخص دكتور المساعدة دي بس: طلب عليه doctorId بيظهر للمساعدة
  /// المرتبطة بنفس الدكتور فقط. الطلبات القديمة من غير doctorId، ولو مفيش
  /// دكتور مرتبط بالحساب، بتفضل ظاهرة (زي السلوك القديم).
  static List<BookingApprovalModel> _mine(List<BookingApprovalModel> all) {
    final my = ClinicSyncService.queueDoctorKey(HiveService.assistantDoctorId);
    if (my == 'clinic') return all;
    return [
      for (final r in all)
        if ((r.doctorId?.trim() ?? '').isEmpty ||
            ClinicSyncService.queueDoctorKey(r.doctorId) == my)
          r,
    ];
  }

  /// كل الطلبات المخزنة ما عدا اللي بتتشال دلوقتي: الطلبات بتاعة دكاترة تانيين
  /// بتفضل في المخزن زي ما هي (المساعدة مبتشوفهاش ومبتمسحهاش).
  static List<BookingApprovalModel> _keepExcept(Set<int> removedIds) => [
        for (final r in BookingApprovalModel.load() ?? const <BookingApprovalModel>[])
          if (!removedIds.contains(r.id)) r,
      ];

  Future<void> load() async {
    emit(const BookingApprovalLoading());
    try {
      final requests = _mine(BookingApprovalModel.load() ?? const []);
      emit(BookingApprovalLoaded(requests: requests, tomorrow: _tomorrow));
      // أي طلب جديد (من جهاز المريض مثلاً عن طريق المزامنة) يظهر لوحده
      _sub ??= HiveService.box(HiveService.appointments)
          .watch(key: 'cash_approval_requests')
          .listen((_) {
        if (!isClosed) _emit(_mine(BookingApprovalModel.load() ?? const []));
      });
    } catch (_) {
      emit(BookingApprovalFailure(LocaleCubit.strings.couldNotLoadTheBooking));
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
      {required bool accepted, int? queueNumber, String? reason}) async {
    // القبول أو الرفض: كارت «طلب حجز جديد» في تنبيهات المساعدة بيتشال،
    // وإلا يفضل «بانتظار التأكيد» للأبد بعد ما الطلب اتحسم.
    await _removeBookingCard(r);
    await NotificationsCubit.addTo(
        // قناة المريض صاحب الطلب بالظبط (patientKey = 'patient:<uid>').
        // الطلبات القديمة من غير patientKey ← القناة المشتركة القديمة.
        (r.patientKey != null && r.patientKey!.isNotEmpty)
            ? r.patientKey!
            : 'patient:me',
        NotificationModel(
          id: 'booking-${r.id}-${DateTime.now().millisecondsSinceEpoch}',
          kind: accepted
              ? NotificationKind.appointmentConfirmed
              : NotificationKind.general,
          title: accepted ? 'تم تأكيد موعدك' : 'تعذر تأكيد موعدك',
          body: accepted
              ? 'تم تأكيد حجزك (${r.type}) ${r.date ?? _tomorrow} الساعة ${r.time}.'
              : ((reason != null && reason.trim().isNotEmpty)
                  ? reason.trim()
                  : 'نعتذر، لم نتمكن من تأكيد حجزك. يمكنك اختيار موعد آخر.'),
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
  }

  /// يشيل كارت «طلب حجز جديد» من قناة عيادة الدكتور (نفس القناة اللي
  /// booking_appointment_model كتب عليها الكارت بالـ id ده).
  Future<void> _removeBookingCard(BookingApprovalModel r) async {
    final apptId = r.appointmentId?.trim() ?? '';
    if (apptId.isEmpty) return;
    final key = _queueKeyFor(r);
    if (key == 'clinic') return;
    await NotificationsCubit.removeById(
        'doctor:$key', 'booking-request-$apptId');
  }

  /// uid المريض صاحب الطلب من patientKey ('patient:<uid>') — بيتخزن على
  /// التذكرة عشان الروشتة ونتيجة الكشف والسجل يتقفلوا على حسابه.
  static String? _patientIdOf(BookingApprovalModel r) {
    final k = r.patientKey?.trim() ?? '';
    if (!k.startsWith('patient:')) return null;
    final id = k.substring(8);
    return (id.isEmpty || id == 'me') ? null : id;
  }

  /// مفتاح طابور الطلب: دكتور الطلب، ولو الطلب من غير doctorId (حجز من
  /// مسار الديمو أو شاشة اتفتحت من غير دكتور) نستخدم دكتور المساعد نفسه
  /// بدل الطابور المشترك 'clinic' — المساعد المرتبط مش بيقرا الطابور
  /// المشترك، فالتذكرة كانت بتضيع عليه.
  static String _queueKeyFor(BookingApprovalModel r) {
    final k = ClinicSyncService.queueDoctorKey(r.doctorId);
    if (k != 'clinic') return k;
    return ClinicSyncService.queueDoctorKey(HiveService.assistantDoctorId);
  }

  /// السعة اليومية: عدد الكشف اليومي (maxPatientsPerDay) من دوكيومنت الدكتور
  /// المنشور اللي بينزل من Firestore، وإلا سعة دوكيومنت الطابور زي ما هي.
  /// نفس مصدر assistant_home_cubit بالظبط عشان الرقم اللي بيتعرض هو اللي
  /// بيتفحص بيه — قبل كده الفحص كان على سعة الطابور لوحدها.
  static int _dailyCapacity(int fallback) {
    final docId = HiveService.assistantDoctorId?.trim() ?? '';
    if (docId.isEmpty) return fallback;
    final key = ClinicSyncService.queueDoctorKey(docId);
    for (final d in PublishedDoctorsModel.docs()) {
      if (ClinicSyncService.queueDoctorKey(d['id']?.toString()) == key) {
        final v = (d['maxPatientsPerDay'] as num?)?.toInt() ?? 0;
        if (v > 0) return v;
      }
    }
    return fallback;
  }

  /// فحص قبل الإضافة (نفس شيكات الحجز اليدوي): العيادة مفتوحة، فيه سعة،
  /// ومفيش نفس الاسم في الطابور. بيرجّع رسالة المنع أو null.
  static String? _precheck(BookingApprovalModel r) {
    final q = QueueControlModel.load(
      doctorKey: _queueKeyFor(r),
      dateIso: r.dateIso,
    );
    // لسه مفيش طابور لليوم ده: مفيش قيود
    if (q == null) return null;
    if (!q.clinicOpen) return LocaleCubit.strings.theClinicIsClosedOpen;
    final capacity = _dailyCapacity(q.capacity);
    if (q.entered + q.waitingCount >= capacity) {
      return LocaleCubit.strings.dailyCapacityIsFullPatients(capacity);
    }
    final inQueue = [
      if (q.current != null) q.current!,
      if (q.next != null) q.next!,
      ...q.waiting,
    ];
    if (inQueue.any((e) => e.patientName.trim() == r.name.trim())) {
      return LocaleCubit.strings.patientIsAlreadyInThe(r.name);
    }
    return null;
  }

  /// قبول طلب واحد وتأكيد موعده: المريض يدخل طابور دكتوره (كاش)، والإشعار
  /// بيأكد الموعد على جهازه برقم الطابور. لو الإرسال فشل الطلب بيفضل زي ما
  /// هو ومفيش رسالة نجاح.
  Future<String> accept(int id) async {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return LocaleCubit.strings.couldNotLoadTheRequests;
    final blocked = _precheck(r);
    if (blocked != null) return blocked;
    // الإرسال الأول: لو فشل، الطلب بيفضل في القايمة ومفيش تأكيد للمريض.
    final number = await ClinicSyncService.enqueuePatientRemote(
      patientName: r.name,
      payment: 'cash',
      visitType: r.type,
      fee: r.price,
      doctorKey: _queueKeyFor(r),
      dateIso: r.dateIso,
      patientId: _patientIdOf(r),
      appointmentMinutes: ClinicSyncService.minutesOfTimeLabel(r.time),
    );
    if (number == null) return LocaleCubit.strings.couldNotAddThePatient;
    await BookingApprovalModel.saveAll(_keepExcept({id}));
    await _notifyPatient(r, accepted: true, queueNumber: number);
    _emit(_requests.where((x) => x.id != id).toList());
    return LocaleCubit.strings.sAppointmentConfirmedAndA(r.name);
  }

  /// قبول كل الطلبات المعروضة بنقرة واحدة.
  Future<String> acceptAll() async {
    final shown = _requests;
    if (shown.isEmpty) return LocaleCubit.strings.noRequests;
    final accepted = <int>{};
    var failed = 0;
    for (final r in shown) {
      if (_precheck(r) != null) {
        failed++;
        continue;
      }
      final number = await ClinicSyncService.enqueuePatientRemote(
        patientName: r.name,
        payment: 'cash',
        visitType: r.type,
        fee: r.price,
        doctorKey: _queueKeyFor(r),
        dateIso: r.dateIso,
        patientId: _patientIdOf(r),
        appointmentMinutes: ClinicSyncService.minutesOfTimeLabel(r.time),
      );
      if (number == null) {
        failed++;
        continue;
      }
      accepted.add(r.id);
      await _notifyPatient(r, accepted: true, queueNumber: number);
    }
    if (accepted.isNotEmpty) {
      await BookingApprovalModel.saveAll(_keepExcept(accepted));
    }
    _emit(_requests.where((x) => !accepted.contains(x.id)).toList());
    if (accepted.isEmpty) return LocaleCubit.strings.couldNotAcceptTheRequests;
    if (failed == 0) return LocaleCubit.strings.requestsAcceptedAndTheirAppointments(accepted.length);
    return LocaleCubit.strings.requestsAcceptedAndFailedCapacity(accepted.length, failed);
  }

  /// رفض طلب بالسبب اللي اتكتب/اتختار في الشيت — السبب هو نص الاعتذار اللي
  /// بيوصل للمريض في الإشعار.
  Future<String> reject(int id, {String? reason}) async {
    final r = _requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return LocaleCubit.strings.couldNotLoadTheRequests;
    final rest = _requests.where((x) => x.id != id).toList();
    await BookingApprovalModel.saveAll(_keepExcept({id}));
    await _notifyPatient(r, accepted: false, reason: reason);
    _emit(rest);
    return LocaleCubit.strings.apologySentTo(r.name);
  }

  /// إعادة تحميل الطلبات من المخزن (زرار حالة «مفيش طلبات»).
  Future<void> reseed() async {
    _emit(_mine(BookingApprovalModel.load() ?? const []));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}