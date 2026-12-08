import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/notifications/models/notification_model.dart';

import '../../models/slot_hold_model.dart';
import 'appointments_state.dart';

/// منطق الحجز والتأكيد وقايمة الانتظار (كان جوه HiveService).
/// HiveService بقى تخزين بس: القراءة والكتابة. القرارات هنا.
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit() : super(AppointmentsInitial());

  static const _pendingColor = 0xFFF2C94C;
  static const _confirmedColor = 0xFF27AE60;

  /// حجز جديد بحالة "بانتظار الدفع". بيرجّع الـ id.
  Future<String> addPendingAppointment({
    required String doctorName,
    required String specialty,
    required String location,
    required String dateText,
    required String timeText,
    required double consultationFee,
    String statusText = 'بانتظار الدفع',
    String primaryButtonText = 'أكمل الدفع',
    int? statusColorValue,
    String? doctorId,
    String? dateIso,
  }) async {
    final current = HiveService.getUpcomingAppointments();
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    current.insert(0, {
      'id': id,
      'doctorName': doctorName,
      'specialty': specialty,
      'location': location,
      'doctorIcon': '👨‍⚕️',
      'statusText': statusText,
      'statusColorValue': statusColorValue ?? _pendingColor,
      'dateTimeText': '$dateText - $timeText',
      'dateText': dateText,
      'timeText': timeText,
      'hasQueue': false,
      'primaryButtonText': primaryButtonText,
      'consultationFee': consultationFee,
      // دكتور الموعد وتاريخه ISO (لو متوفرين) — بيحددوا دوكيومنت الطابور
      // اللي التذكرة بتدخله بعد الدفع/القبول (طابور الدكتور في يوم الموعد).
      if (doctorId != null) 'doctorId': doctorId,
      if (dateIso != null) 'dateIso': dateIso,
      // حساب المريض صاحب الموعد (uid): بيتقفل عليه الإشعار والروشتة
      // ونتيجة الكشف والسجل الطبي.
      'patientId': FirebaseAuth.instance.currentUser?.uid ?? '',
    });

    await HiveService.saveUpcomingAppointments(current);
    await ClinicSyncService.pushAppointments(current);
    return id;
  }

  /// بعد الدفع: الحجز يبقى مؤكد، والمريض ياخد رقم حقيقي من الطابور
  /// المشترك في Firestore (نفس الرقم اللي المساعد والدكتور شايفينه).
  Future<void> confirmPaid(String appointmentId) async {
    final current = HiveService.getUpcomingAppointments();
    if (current.isEmpty) return;

    Map<String, dynamic> asMap(dynamic raw) => raw is Map
        ? raw.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};

    final target = current
        .map(asMap)
        .firstWhere((m) => m['id'] == appointmentId, orElse: () => {});
    if (target.isEmpty) return;
    // اتأكد قبل كده (صفحة النجاح ممكن تتنادى مرتين): منضيفش رقم تاني.
    if (target['hasQueue'] == true) return;

    // المحاولة الأولى: رقم من الطابور المشترك (Firestore transaction).
    // لو مفيش نت: عدّ محلي (المؤكدين لنفس الدكتور في نفس اليوم + 1).
    final profileName = HiveService.getPatientProfile()?.fullName.trim();
    int? number = await ClinicSyncService.enqueuePatientRemote(
      patientName: (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
      payment: 'online',
      visitType: 'كشف جديد',
      fee: ((target['consultationFee'] as num?) ?? 0).toInt(),
      doctorKey:
          ClinicSyncService.queueDoctorKey(target['doctorId']?.toString()),
      dateIso: target['dateIso']?.toString(),
      patientId: target['patientId']?.toString(),
      // وقت الموعد: الترقية بترتيب الوقت مش ترتيب الدفع/الحجز.
      appointmentMinutes:
          ClinicSyncService.minutesOfTimeLabel(target['timeText']?.toString()),
    );
    number ??= current
            .map(asMap)
            .where((m) =>
                m['id'] != appointmentId &&
                m['hasQueue'] == true &&
                m['doctorName'] == target['doctorName'] &&
                (m['dateText'] ?? m['dateTimeText']) ==
                    (target['dateText'] ?? target['dateTimeText']))
            .length +
        1;

    // إشعار دكتور العيادة ومساعده: المريض دفع أونلاين
    // ('doctor:<uid>'). المواعيد القديمة من غير doctorId مفيش قناة لها.
    final notifyDoctorKey =
        ClinicSyncService.queueDoctorKey(target['doctorId']?.toString());
    if ((target['doctorId']?.toString().trim() ?? '').isNotEmpty &&
        notifyDoctorKey != 'clinic') {
      final paidPatient =
          HiveService.getPatientProfile()?.fullName.trim() ?? 'المريض';
      await NotificationsCubit.addTo(
        'doctor:$notifyDoctorKey',
        NotificationModel(
          id: 'paid-$appointmentId',
          kind: NotificationKind.payment,
          title: 'دفع أونلاين',
          body: '$paidPatient دفع كشف يوم '
              '${target['dateText'] ?? target['dateTimeText'] ?? ''} — '
              'رقم الطابور $number.',
          highlights: [paidPatient, 'رقم $number'],
          createdAt: DateTime.now(),
          data: {
            'appointmentId': appointmentId,
            'queueNumber': number,
            'doctorName': target['doctorName'],
          },
        ),
      );
    }

    final updated = [
      for (final raw in current)
        asMap(raw)['id'] == appointmentId
            ? {
                ...asMap(raw),
                'statusText': 'مؤكد',
                'statusColorValue': _confirmedColor,
                'hasQueue': true,
                // زرار الكارت بقى «تتبع الطابور اللحظي» مش «أكمل الدفع»
                'primaryButtonText': 'تتبع الطابور اللحظي',
                'queueNumber': number,
                'queueText': 'دورك الحالي: رقم $number',
                'totalQueueText': 'من $number',
                'progressValue': (number - 1) / number,
              }
            : raw,
    ];

    await HiveService.saveUpcomingAppointments(updated);
    await ClinicSyncService.pushAppointments(updated);
    // الموعد اتأكد: المعاد يفضل مقفول على كل الأجهزة (مش يتحرر) عشان محدش
    // تاني يشوفه متاح بعد ما اتحجز.
    await SlotHoldModel.bookSlot(
      appointmentId: appointmentId,
      doctorName: target['doctorName']?.toString() ?? '',
      date: target['dateText']?.toString() ??
          (target['dateTimeText']?.toString() ?? '').split(' - ').first,
      time: target['timeText']?.toString() ?? '',
      patientName: (profileName != null && profileName.isNotEmpty)
          ? profileName
          : 'مريض',
      patientId: target['patientId']?.toString(),
    );
    // ولو كان فيه طلب في قائمة الانتظار الذكية لنفس الدكتور في نفس اليوم
    // يتشال — المريض بقى عنده موعد مؤكد فميفضلش «منتظر».
    await ClinicSyncService.removeMyWaitlistEntry(
      doctorName: target['doctorName']?.toString() ?? '',
      date: target['dateText']?.toString() ??
          target['dateTimeText']?.toString().split(' - ').first ??
          '',
    );
  }

  /// الانضمام لقايمة الانتظار الذكية. قايمة واحدة بس (my_active_queues).
  Future<void> joinWaitlist({
    required String doctorName,
    required String specialty,
    required String requestedDate,
    required String consultationType,
    required double consultationFee,
  }) async {
    final current = HiveService.getActiveQueues();

    final alreadyIn = current.any((raw) =>
        raw is Map &&
        raw['doctorName'] == doctorName &&
        raw['requestedDate'] == requestedDate);
    if (alreadyIn) return;

    current.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'doctorName': doctorName,
      'specialty': specialty,
      'doctorIcon': '👨‍⚕️',
      'requestedDate': requestedDate,
      'consultationType': consultationType,
      'joinedAt': DateTime.now().toIso8601String(),
      'statusText': 'في انتظار إتاحة موعد من ملغي...',
      'queueBannerText': 'أنت الآن في قائمة الانتظار الذكية 🔔',
      'consultationFee': consultationFee,
    });

    await HiveService.saveActiveQueues(current);
  }
}
