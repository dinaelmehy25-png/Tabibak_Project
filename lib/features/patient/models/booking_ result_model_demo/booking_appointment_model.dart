import 'package:firebase_auth/firebase_auth.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/notifications/models/notification_model.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';

import '../../cubit/appointments_cubit_state/appointments_cubit.dart';
import '../../cubit/bookin_cuibt_state/booking_cubit.dart';
import '../../cubit/bookin_cuibt_state/booking_state.dart';
import '../appointmemt_model_demo/appointment_model.dart';
import '../published_doctors_model.dart';
import '../slot_hold_model.dart';

/// دكتور فاضي (من غير أي بيانات وهمية) لو الشاشة اتفتحت من غير دكتور.
const _emptyDoctor = BookingDoctor(
  id: '',
  name: '',
  specialty: '',
  location: '',
  rating: 0,
  price: 0,
);

class BookingAppointmentModel {
  static const String defaultTimeLabel = '05:00 م';
  static const String fallbackDateLabel = 'الخميس 22 أكتوبر';

  /// هل عيادة الدكتور ده مفتوحة للحجز الجديد؟
  ///
  /// الحالة بيكتبها الدكتور/المساعدة في دوكيومنت طابور اليوم
  /// (clinics/<clinicId>/queue_days/<date>_<doctorKey> تحت clinic_open)،
  /// وليستنر ClinicSyncService بينزّل الدوكيومنت كله على كل الأجهزة في
  /// box الطوابير بمفتاح today:<doctorKey>. مفيش دوكيومنت لليوم = مفيش
  /// قيود (نفس قاعدة المساعدة: مفيش طابور يعني العيادة مفتوحة).
  static bool isClinicOpen(String? doctorId) {
    try {
      final key = ClinicSyncService.queueDoctorKey(doctorId);
      final raw = HiveService.box(HiveService.queue)
          .get(ClinicSyncService.queueCacheKey(key));
      if (raw is! Map) return true;
      return raw['clinic_open'] as bool? ?? true;
    } catch (_) {
      return true;
    }
  }

  /// حماية من الضغط المزدوج على زرار التأكيد (حجز واحد في نفس الوقت).
  static Future<String>? _inFlight;

  static Future<String> _once(Future<String> Function() run) {
    final running = _inFlight;
    if (running != null) return running;
    final f = run();
    _inFlight = f;
    f.whenComplete(() => _inFlight = null);
    return f;
  }

  /// موعد معلق (بدون رقم طابور) لنفس الدكتور/اليوم/الساعة وبنفس الحالة،
  /// عشان الرجوع من الدفع والتأكيد تاني ما يعملش موعد مكرر. بيرجّع id أو null.
  static String? _findPendingId({
    required String doctorName,
    required String dateText,
    required String timeText,
    required String statusText,
  }) {
    for (final raw in HiveService.getUpcomingAppointments()) {
      if (raw is! Map) continue;
      if (raw['hasQueue'] == true) continue;
      if (raw['doctorName'] == doctorName &&
          (raw['dateText'] ?? raw['dateTimeText']) == dateText &&
          raw['timeText'] == timeText &&
          raw['statusText'] == statusText) {
        return raw['id']?.toString();
      }
    }
    return null;
  }

  static AppointmentModel buildDraftModel(
    BookingLoaded state, {
    String id = '',
    BookingDoctor? doctor,
  }) {
    final d = doctor ?? _emptyDoctor;
    final timeStr = state.selectedTime ?? defaultTimeLabel;
    return AppointmentModel.legacy(
      id: id,
      doctorName: d.name,
      specialty: d.specialty,
      location: d.location,
      dateText: state.selectedDate,
      timeText: timeStr,
      consultationType: state.consultationType,
      consultationFee: state.totalAmount,
      status: 'pending',
    );
  }

  static Future<void> saveDraftFromState(
    BookingLoaded state, {
    String id = '',
    BookingDoctor? doctor,
  }) async {
    final model = buildDraftModel(state, id: id, doctor: doctor);
    await HiveService.saveBookingDraft(model.toMap());
  }

  /// حجز بالدفع أونلاين: بيسجّل الموعد «بانتظار الدفع» (عن طريق
  /// AppointmentsCubit، فبيتزامن مع Firestore) وبيحفظ المسودة.
  /// بيرجّع الـ id اللي شاشة الدفع محتاجاه.
  static Future<String> persistBookingDraftAndAppointment(
    BookingLoaded state, {
    BookingDoctor? doctor,
  }) =>
      _once(() => _persistOnline(state, doctor: doctor));

  static Future<String> _persistOnline(
    BookingLoaded state, {
    BookingDoctor? doctor,
  }) async {
    final d = doctor ?? _emptyDoctor;
    // العيادة مقفولة مؤقتًا: مفيش موعد معلق ولا قفل معاد
    if (!isClinicOpen(d.id)) return '';
    // معاد وقته عدّى النهارده: مفيش حجز ولا قفل معاد
    if (PublishedDoctorsModel.isPastSlot(
        state.selectedDate, state.selectedTime ?? defaultTimeLabel)) {
      return '';
    }
    final existingId = _findPendingId(
      doctorName: d.name,
      dateText: state.selectedDate,
      timeText: state.selectedTime ?? defaultTimeLabel,
      statusText: 'بانتظار الدفع',
    );
    final String appointmentId = existingId ??
        await AppointmentsCubit().addPendingAppointment(
          doctorName: d.name,
          specialty: d.specialty,
          location: d.location,
          dateText: state.selectedDate,
          timeText: state.selectedTime ?? defaultTimeLabel,
          consultationFee: state.totalAmount,
          doctorId: d.id,
          dateIso: PublishedDoctorsModel.dateIsoFor(state.selectedDate),
        );

    final persistedModel = buildDraftModel(state, id: appointmentId, doctor: d);
    await HiveService.saveBookingDraft(persistedModel.toMap());

    // قفل المعاد مؤقتًا (10 دقائق) على كل الأجهزة لحد ما الدفع يخلص
    final profileName = HiveService.getPatientProfile()?.fullName.trim();
    await SlotHoldModel.holdSlot(
      appointmentId: appointmentId,
      doctorName: d.name,
      date: state.selectedDate,
      time: state.selectedTime ?? defaultTimeLabel,
      patientName: (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
    );

    return appointmentId;
  }

  /// كشف بالدفع في العيادة: الموعد يفضل «بانتظار تأكيد العيادة» + طلب كاش
  /// يوصل للمساعد (clinics/main/booking_requests عن طريق ClinicSyncService).
  static Future<String> submitClinicCashRequest(
    BookingLoaded state, {
    BookingDoctor? doctor,
  }) =>
      _once(() => _submitCash(state, doctor: doctor));

  static Future<String> _submitCash(
    BookingLoaded state, {
    BookingDoctor? doctor,
  }) async {
    final d = doctor ?? _emptyDoctor;
    // العيادة مقفولة مؤقتًا: مفيش طلب حجز كاش للمساعدة
    if (!isClinicOpen(d.id)) return '';
    final timeStr = state.selectedTime ?? defaultTimeLabel;
    // معاد وقته عدّى النهارده: مفيش طلب كاش للمساعدة
    if (PublishedDoctorsModel.isPastSlot(state.selectedDate, timeStr)) {
      return '';
    }

    final existingId = _findPendingId(
      doctorName: d.name,
      dateText: state.selectedDate,
      timeText: timeStr,
      statusText: 'بانتظار تأكيد العيادة',
    );
    // طلب الكاش اتبعت قبل كده لنفس الموعد: ما نكررهوش
    if (existingId != null) return existingId;

    final appointmentId = await AppointmentsCubit().addPendingAppointment(
      doctorName: d.name,
      specialty: d.specialty,
      location: d.location,
      dateText: state.selectedDate,
      timeText: timeStr,
      consultationFee: state.totalAmount,
      statusText: 'بانتظار تأكيد العيادة',
      primaryButtonText: 'بانتظار التأكيد',
      doctorId: d.id,
      dateIso: PublishedDoctorsModel.dateIsoFor(state.selectedDate),
    );

    final profileName = HiveService.getPatientProfile()?.fullName.trim();
    final patientLabel =
        (profileName != null && profileName.isNotEmpty) ? profileName : 'مريض';
    final box = HiveService.box(HiveService.appointments);
    final requests = List.from(
        box.get('cash_approval_requests', defaultValue: const []) as List);
    requests.add({
      'id': DateTime.now().millisecondsSinceEpoch,
      'name': (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
      'meta': '',
      'from_app': true,
      'time': timeStr,
      'type': 'كشف جديد',
      'price': state.totalAmount.round(),
      'note': 'حجز ${state.selectedDate} - $timeStr مع ${d.name}',
      // ربط بموعد المريض: قبول/رفض المساعد بيأكد/يلغي الموعد ده على جهازه
      'appointmentId': appointmentId,
      'doctorName': d.name,
      'date': state.selectedDate,
      'patientKey': ClinicSyncService.patientKey,
      // دكتور الموعد وتاريخه ISO — المساعد بيستخدمهم عشان التذكرة تدخل
      // طابور الدكتور ده في يوم الموعد (مش طابور عيادة واحد مشترك).
      'doctorId': d.id,
      'dateIso': PublishedDoctorsModel.dateIsoFor(state.selectedDate),
    });
    await box.put('cash_approval_requests', requests);
    await ClinicSyncService.pushBookingRequests(requests);

    // إشعار دكتور العيادة ومساعده: طلب حجز كاش جديد على قناتهم
    // ('doctor:<uid>'). الطلب من غير doctorId (شاشة من غير دكتور) مفيش
    // قناة تتبعت لها.
    final notifyDoctorKey = ClinicSyncService.queueDoctorKey(d.id);
    if (d.id.trim().isNotEmpty && notifyDoctorKey != 'clinic') {
      await NotificationsCubit.addTo(
        'doctor:$notifyDoctorKey',
        NotificationModel(
          id: 'booking-request-$appointmentId',
          kind: NotificationKind.booking,
          title: 'طلب حجز جديد',
          body: '$patientLabel حجز '
              '${state.consultationType == 'clinic_pay_at_clinic' ? 'كشف في العيادة (دفع في العيادة)' : (state.consultationType == 'clinic' ? 'كشف في العيادة (دفع أونلاين)' : state.consultationType)} '
              'يوم ${state.selectedDate} الساعة $timeStr — بانتظار التأكيد.',
          highlights: [patientLabel, state.selectedDate, timeStr],
          createdAt: DateTime.now(),
          data: {
            'appointmentId': appointmentId,
            'doctorName': d.name,
            'date': state.selectedDate,
            'time': timeStr,
          },
        ),
      );
    }

    // طلب الحجز اتبعت: المعاد يفضل مقفول على كل الأجهزة لحد ما العيادة
    // تقبل أو ترفض (الرفض بيرجّعه متاح تاني).
    await SlotHoldModel.bookSlot(
      appointmentId: appointmentId,
      doctorName: d.name,
      date: state.selectedDate,
      time: timeStr,
      patientName: (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
    );

    return appointmentId;
  }

  /// الانضمام لقايمة الانتظار الذكية: بيتسجّل باسم المريض ودكتوره المختار،
  /// بيتزامن مع Firestore (المساعد والدكتور يشوفوه)، وبيظهر كارت في مواعيدي.
  static Future<void> joinSmartWaitlist(
    BookingLoaded state, {
    BookingDoctor? doctor,
  }) async {
    final d = doctor ?? _emptyDoctor;
    // العيادة مقفولة مؤقتًا: مفيش انضمام لقائمة الانتظار (الشاشة بتقفل
    // الزرار كمان، وده حاجز أمان لأي نداء تاني)
    if (!isClinicOpen(d.id)) return;
    // اليوم قافله الدكتور بنفسه: مفيش انضمام لقائمة الانتظار
    if (!PublishedDoctorsModel.worksOnDate(d.id, d.name, state.selectedDate)) {
      return;
    }
    final profileName = HiveService.getPatientProfile()?.fullName.trim();
    // الـ uid بتاع المريض المسجل (لو عامل لوجين): بيتخزن مع الطلب عشان
    // عروض «موعد متاح» تتوجّه بالحساب مش بالاسم (اسمين متشابهين متحتارش)
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    // الطلب لازم يبقى معاه id: pushWaitlist بيرفع للـ Firestore بالـ id،
    // وأي عنصر من غير id بيتجاهل في _upsertCollection، فكان الطلب بيفضل
    // محلي على جهاز المريض وميوصلش للمساعدة ولا للدكتور خالص.
    final dateIso = PublishedDoctorsModel.dateIsoFor(state.selectedDate);
    final entry = <String, dynamic>{
      'id':
          'wait-${uid.isNotEmpty ? uid : DateTime.now().millisecondsSinceEpoch}'
              '-${d.id.isNotEmpty ? d.id : 'doc'}-$dateIso',
      'patientName': (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
      if (uid.isNotEmpty) 'patientId': uid,
      'doctorName': d.name,
      // uid الدكتور: المساعدة المرتبطة بيه بس هي اللي بتشوف الطلب ده
      if (d.id.isNotEmpty) 'doctorId': d.id,
      'date': state.selectedDate,
      'consultationType': state.consultationType,
      'joinedAt': DateTime.now().toIso8601String(),
    };
    await HiveService.addToSmartWaitlist(entry);

    // مزامنة قائمة الانتظار مع Firestore: بنرفع طلب المريض ده بس. الليستة
    // المحلية فيها طلبات ناس تانية جاية من السيرفر، ورفعها كلها كان بيعيد
    // كتابة patientKey بتاعها لحساب المريض اللي بيرفع.
    await ClinicSyncService.pushWaitlist([entry]);

    // كارت «في الانتظار» في مواعيدي (قايمة واحدة بس: my_active_queues)
    await AppointmentsCubit().joinWaitlist(
      doctorName: d.name,
      specialty: d.specialty,
      requestedDate: state.selectedDate,
      consultationType: state.consultationType,
      consultationFee: state.totalAmount,
    );
  }

  static void onDateSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String fullDateString, {
    BookingDoctor? doctor,
  }) {
    cubit.selectDate(fullDateString);
    final updatedState = BookingLoaded(
      selectedDate: fullDateString,
      selectedTime: null, // تغيير اليوم بيمسح الساعة المختارة
      consultationType: state.consultationType,
      totalAmount: state.totalAmount,
    );
    saveDraftFromState(updatedState, doctor: doctor);
  }

  static void onTimeSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String timeStr, {
    BookingDoctor? doctor,
  }) {
    cubit.selectTime(timeStr);
    final updatedState = BookingLoaded(
      selectedDate: state.selectedDate,
      selectedTime: timeStr,
      consultationType: state.consultationType,
      totalAmount: state.totalAmount,
    );
    saveDraftFromState(updatedState, doctor: doctor);
  }

  static void onConsultationTypeSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String typeKey,
    double fee, {
    BookingDoctor? doctor,
  }) {
    cubit.selectConsultationType(typeKey, fee);
    final updatedState = BookingLoaded(
      selectedDate: state.selectedDate,
      selectedTime: state.selectedTime,
      consultationType: typeKey,
      totalAmount: fee,
    );
    saveDraftFromState(updatedState, doctor: doctor);
  }
}
