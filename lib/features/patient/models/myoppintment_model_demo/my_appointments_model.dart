import 'package:flutter/material.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/notifications/cubit/notifications_cubit.dart';
import 'package:tabibak/features/notifications/models/notification_model.dart';
import '../published_doctors_model.dart';
import '../slot_hold_model.dart';

class MyAppointmentsModel {
  int selectedTabIndex;
  List upcomingAppointments;
  List activeQueues;
  List cancelledAppointments;

  MyAppointmentsModel({
    this.selectedTabIndex = 0,
    List? upcomingAppointments,
    List? activeQueues,
    List? cancelledAppointments,
  })  : upcomingAppointments = upcomingAppointments ?? [],
        activeQueues = activeQueues ?? [],
        cancelledAppointments = cancelledAppointments ?? [];

  static String safeStr(dynamic value, String fallback) {
    if (value == null) return fallback;
    final s = value.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  Future<void> loadFromHive() async {
    final savedUpcoming = HiveService.getUpcomingAppointments();
    final savedQueues = HiveService.getActiveQueues();
    final savedCancelled = HiveService.getCancelledAppointments();

    // مفيش بيانات تجريبية: القوائم الفاضية بتفضل فاضية والشاشة بتعرض
    /// حالة «لا توجد مواعيد».
    if (savedUpcoming.isEmpty &&
        savedQueues.isEmpty &&
        savedCancelled.isEmpty) {
      upcomingAppointments = [];
      activeQueues = [];
      cancelledAppointments = [];
    } else {
      upcomingAppointments = savedUpcoming.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        final colorValue = m['statusColorValue'] as int?;
        final isQueue = m['hasQueue'] == true;
        final statusText = safeStr(m['statusText'], 'مؤكد');
        final primaryButtonText = safeStr(
          m['primaryButtonText'],
          isQueue ? 'تتبع الطابور اللحظي' : 'أكمل الدفع',
        );

        return {
          ...m,
          'id': safeStr(m['id'], '0'),
          'doctorName': safeStr(m['doctorName'], 'د. أحمد حسام'),
          'specialty': safeStr(m['specialty'], 'استشاري الباطنية'),
          'location': safeStr(m['location'], 'شبين الكوم - برج الأطباء'),
          'doctorIcon': safeStr(m['doctorIcon'], '👨‍⚕️'),
          'statusText': statusText,
          'statusColor': m['statusColor'] is Color
              ? m['statusColor']
              : Color(colorValue ?? 0xFF27AE60),
          'dateTimeText':
              safeStr(m['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
          'hasQueue': isQueue,
          'queueText': safeStr(m['queueText'], 'دورك الحالي: رقم 4'),
          'totalQueueText': safeStr(m['totalQueueText'], 'من 12'),
          'progressValue':
              ((m['progressValue'] as num?) ?? (4 / 12)).toDouble(),
          'primaryButtonText': primaryButtonText,
          'primaryButtonIcon': m['primaryButtonIcon'] is IconData
              ? m['primaryButtonIcon']
              : (isQueue ? Icons.location_on_outlined : Icons.payment_outlined),
          'consultationFee':
              ((m['consultationFee'] as num?) ?? 350.0).toDouble(),
        };
      }).toList();

      activeQueues = savedQueues.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        return {
          ...m,
          'id': safeStr(m['id'], '201'),
          'doctorName': safeStr(m['doctorName'], 'د. آلاء عبدالرحمن'),
          'specialty': safeStr(m['specialty'], 'استشاري النساء والتوليد'),
          'doctorIcon': safeStr(m['doctorIcon'], '👩‍⚕️'),
          'requestedDate':
              safeStr(m['requestedDate'], 'اليوم - السبت 12 أكتوبر'),
          'statusText':
              safeStr(m['statusText'], 'في انتظار إتاحة موعد من ملغي...'),
          'queueBannerText': safeStr(
              m['queueBannerText'], 'أنت الآن في قائمة الانتظار الذكية 🔔'),
          'consultationFee':
              ((m['consultationFee'] as num?) ?? 350.0).toDouble(),
        };
      }).toList();

      cancelledAppointments = savedCancelled.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        return {
          ...m,
          'id': safeStr(m['id'], '0'),
          'doctorName': safeStr(m['doctorName'], 'د. أحمد حسام'),
          'specialty': safeStr(m['specialty'], 'استشاري الباطنية'),
          'dateTimeText':
              safeStr(m['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
          'doctorIcon': safeStr(m['doctorIcon'], '👨‍⚕️'),
          'statusText': safeStr(m['statusText'], 'ملغي'),
          'statusType': safeStr(m['statusType'], 'cancelled'),
        };
      }).toList();
    }
  }

  Future<void> persistAll() async {
    // نسخة ثابتة من القوايم في أول الدالة: الشاشة بتقرا من المخزن على أي
    // تغيير، فممكن تعيد بناء القوايم في نص الحفظ وتمسح اللي لسه مضاف
    // (زي صف الملغاة). القوايم دي بتتحفظ زي ما هي في اللحظة دي.
    final upcomingSnapshot = List.from(upcomingAppointments);
    final queuesSnapshot = List.from(activeQueues);
    final cancelledSnapshot = List.from(cancelledAppointments);

    final serializableUpcoming = upcomingSnapshot.map((item) {
      final copy = Map.from(item as Map);
      final col = copy.remove('statusColor');
      copy.remove('primaryButtonIcon');
      if (col is Color) {
        copy['statusColorValue'] = col.toARGB32();
      }
      return copy;
    }).toList();

    // المواعيد اللي اتشالت (إلغاء) بتتحذف من Firestore بالـ id بس
    final prevUpcoming = HiveService.box(HiveService.appointments)
            .get('my_upcoming_appointments', defaultValue: const []) as List? ??
        const [];
    await HiveService.saveUpcomingAppointments(serializableUpcoming);
    await HiveService.saveActiveQueues(queuesSnapshot);
    await HiveService.saveCancelledAppointments(cancelledSnapshot);
    // نفس التغيير يوصل للدكتور والمساعد (الفشل صامت: النسخة المحلية هي الأساس)
    try {
      await ClinicSyncService.pushAppointments(serializableUpcoming,
          removed: ClinicSyncService.removedBetween(
              prevUpcoming, serializableUpcoming));
    } catch (_) {}
  }

  /// طلبات الكاش (clinics/main/booking_requests) المرتبطة بالموعد ده:
  /// [newDate]/[newTime] بيحدّثوها، وبدونهم بتتشال (إلغاء الموعد).
  Future<void> _syncCashRequests(String appointmentId,
      {String? newDate, String? newTime}) async {
    try {
      final box = HiveService.box(HiveService.appointments);
      final raw = List.from(
          box.get('cash_approval_requests', defaultValue: const []) as List);
      var changed = false;
      final updated = <dynamic>[];
      for (final r in raw) {
        if (r is Map && r['appointmentId']?.toString() == appointmentId) {
          changed = true;
          if (newDate == null) continue; // إلغاء: شيل الطلب
          updated.add({...r, 'date': newDate, 'time': newTime ?? r['time']});
        } else {
          updated.add(r);
        }
      }
      if (!changed) return;
      await box.put('cash_approval_requests', updated);
      await ClinicSyncService.pushBookingRequests(updated,
          removed: ClinicSyncService.removedBetween(raw, updated));
    } catch (_) {}
  }

  /// اسم المريض من البروفايل (نفس الاسم اللي اتسجّل به في الطابور).
  static String _patientName() {
    final n = HiveService.getPatientProfile()?.fullName.trim();
    return (n != null && n.isNotEmpty) ? n : 'مريض';
  }

  /// تاريخ الموعد بصيغة «السبت 12 أكتوبر» (نفس صيغة قائمة الانتظار).
  static String _dateOf(Map appointment) {
    final d = appointment['dateText']?.toString().trim() ?? '';
    if (d.isNotEmpty) return d;
    return safeStr(appointment['dateTimeText'], '').split(' - ').first.trim();
  }

  /// ساعة الموعد («04:30 م») من timeText أو من نص التاريخ الكامل.
  static String _timeOf(Map appointment) {
    final t = appointment['timeText']?.toString().trim() ?? '';
    if (t.isNotEmpty) return t;
    final parts = safeStr(appointment['dateTimeText'], '').split(' - ');
    return parts.length > 1 ? parts.sublist(1).join(' - ').trim() : '';
  }

  /// إشعار للمساعد إن معاد اتلغى/اتعدّل (نفس كارت الإلغاء المعتاد عندها
  /// بزرار «إتاحة الموعد لقائمة الانتظار»). بيتبعت دايمًا حتى لو مفيش حد
  /// في قائمة الانتظار، عشان الإلغاء يبان كإلغاء مش كحجز.
  static Future<void> _notifyAssistantSlotFreed({
    required String appointmentId,
    required String doctorName,
    required String date,
    required String time,
    required bool rescheduled,
    String doctorId = '',
  }) async {
    if (doctorName.isEmpty || date.isEmpty) return;
    try {
      final name = _patientName();
      await NotificationsCubit.addTo(
        // قناة عيادة الدكتور صاحب المعاد: بتوصل للدكتور والمساعدة بتاعته
        // بس، مش لكل مساعدة في التطبيق. مواعيد قديمة من غير doctorId ←
        // القناة المشتركة القديمة.
        doctorId.isNotEmpty
            ? (doctorId.startsWith('doctor:') ? doctorId : 'doctor:$doctorId')
            : 'assistant:me',
        NotificationModel(
          id: 'slot-freed-$appointmentId-'
              '${DateTime.now().millisecondsSinceEpoch}',
          kind: NotificationKind.cancellation,
          title: rescheduled ? 'تعديل موعد' : 'إلغاء حجز',
          body: rescheduled
              ? 'قام المريض ($name) بتعديل موعده يوم $date الساعة $time وأصبح المكان متاحًا.'
              : 'قام المريض ($name) بإلغاء موعده يوم $date الساعة $time وأصبح المكان متاحًا.',
          highlights: [name, if (time.isNotEmpty) time],
          createdAt: DateTime.now(),
          urgent: true,
          actionLabel: '📣 إتاحة الموعد لقائمة الانتظار',
          doneBody: 'تم إرسال الموعد المتاح $time للمرضى في قائمة الانتظار.',
          doneBadge: 'تم الإخطار ✅',
          doneMessage: 'تم إتاحة الموعد لقائمة الانتظار',
          data: {
            'appointmentId': appointmentId,
            'doctorName': doctorName,
            'date': date,
            'time': time,
            'patientName': name,
            if (rescheduled) 'rescheduled': true,
          },
        ),
      );
    } catch (_) {}
  }

  /// أقل مدة مسموح بيها بين الإلغاء ومعاد الموعد.
  static const int cancelCutoffMinutes = 120;

  /// الرسالة الموحّدة اللي بتتعرض للمريض لما الإلغاء مرفوض.
  static const String cancelCutoffMessage =
      'مش ممكن تلغي الموعد قبل معاده بأقل من ساعتين';

  /// سبب منع إلغاء الموعد (نص جاهز للعرض)، أو null لو الإلغاء مسموح.
  /// المواعيد القديمة اللي مفيهاش dateIso أو وقت مفهوم بتفضل مسموحة.
  static String? cancelBlockReason(Map appointment) {
    final iso = safeStr(appointment['dateIso'], '');
    final minutes = ClinicSyncService.minutesOfTimeLabel(_timeOf(appointment));
    if (iso.isEmpty || minutes == null) return null;
    final day = DateTime.tryParse(iso);
    if (day == null) return null;
    final at =
        DateTime(day.year, day.month, day.day).add(Duration(minutes: minutes));
    final limit =
        DateTime.now().add(const Duration(minutes: cancelCutoffMinutes));
    if (!at.isAfter(limit)) return cancelCutoffMessage;
    return null;
  }

  /// بيرجّع null لو الإلغاء تم، أو سبب المنع (نص جاهز للعرض) لو مرفوض.
  Future<String?> cancelAppointment(Map appointment) async {
    final block = cancelBlockReason(appointment);
    if (block != null) return block;
    final apptId = safeStr(appointment['id'], '0');
    upcomingAppointments.removeWhere((item) => item['id'] == appointment['id']);
    // صف واحد بس في الملغاة لكل موعد: نشيل أي نسخة قديمة بنفس الـ id
    cancelledAppointments.removeWhere((item) => item['id'] == apptId);
    cancelledAppointments.insert(0, {
      'id': apptId,
      'doctorName': safeStr(appointment['doctorName'], 'د. أحمد حسام'),
      'specialty': safeStr(appointment['specialty'], 'استشاري الباطنية'),
      'dateTimeText':
          safeStr(appointment['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
      'doctorIcon': safeStr(appointment['doctorIcon'], '👨‍⚕️'),
      'statusText': 'ملغي',
      'statusType': 'cancelled',
    });
    // الحفظ قبل تحرير الحجز المؤقت: التحرير بيكتب في نفس مخزن المواعيد،
    // والشاشة بتقرا من المخزن على أي تغيير، فلو الحفظ اتأخر الموعد بيرجع
    // للقادمة تاني وبيتضاعف في الملغاة. وpersistAll هو اللي بيبعت الحذف
    // للسيرفر عن طريق removedBetween.
    await persistAll();
    await SlotHoldModel.releaseHold(apptId);
    await _syncCashRequests(apptId);
    // موعد مؤكد (له رقم طابور): شيل تذكرته من الطابور المشترك عشان
    // تختفي من شاشة الدكتور والمساعد والرقم يتاح لغيره
    final qn = (appointment['queueNumber'] as num?)?.toInt();
    if (appointment['hasQueue'] == true && qn != null) {
      try {
        await ClinicSyncService.removeQueueTicket(
          number: qn,
          patientName: _patientName(),
          doctorKey: ClinicSyncService.queueDoctorKey(
              appointment['doctorId']?.toString()),
          dateIso: appointment['dateIso']?.toString(),
          patientId: appointment['patientId']?.toString(),
        );
      } catch (_) {}
    }
    // بلّغ المساعد/الدكتور إن الموعد اتلغى: كارت إلغاء بزرار إتاحة المكان
    // للناس المنتظرة. بيتبعت دايمًا عشان الإلغاء يبان كإلغاء مش كحجز.
    await _notifyAssistantSlotFreed(
      appointmentId: appointment['id']?.toString() ?? '',
      doctorName: safeStr(appointment['doctorName'], ''),
      date: _dateOf(appointment),
      time: _timeOf(appointment),
      rescheduled: false,
      doctorId: safeStr(appointment['doctorId'], ''),
    );
    // شيل كارت «طلب حجز جديد» القديم لنفس الموعد من قناة دكتوره، عشان
    // المساعدة متشوفش حجز لسه «بانتظار التأكيد» على موعد اتلغى.
    final notifyKey =
        ClinicSyncService.queueDoctorKey(appointment['doctorId']?.toString());
    if (notifyKey != 'clinic') {
      try {
        await NotificationsCubit.removeById(
            'doctor:$notifyKey', 'booking-request-$apptId');
      } catch (_) {}
    }
    return null;
  }

  /// تعديل الموعد: بيحدّث التاريخ والساعة (dateText/timeText كمان، عشان
  /// حجز الساعات يشتغل صح)، وينقل الحجز المؤقت للمعاد الجديد، ويزامن.
  Future<void> updateAppointmentDateTime(
      String appointmentId, String newDateTime) async {
    final text = safeStr(newDateTime, 'السبت 12 أكتوبر - 04:30 م');
    final parts = text.split(' - ');
    final newDate = parts.first;
    final newTime = parts.length > 1 ? parts.sublist(1).join(' - ') : '';

    final index =
        upcomingAppointments.indexWhere((item) => item['id'] == appointmentId);
    if (index != -1) {
      final item = upcomingAppointments[index] as Map;
      final oldDate = _dateOf(item);
      final oldTime = _timeOf(item);
      // تاريخ الموعد القديم ISO قبل التعديل — التذكرة القديمة بتتشال من
      // دوكيومنت الطابور بتاع اليوم القديم.
      final oldDateIso = item['dateIso']?.toString();
      item['dateTimeText'] = text;
      item['dateText'] = newDate;
      item['timeText'] = newTime;
      item['dateIso'] = PublishedDoctorsModel.dateIsoFor(newDate);
      if (item['hasQueue'] != true) {
        // موعد معلق: انقل القفل المؤقت للمعاد الجديد
        final profileName = HiveService.getPatientProfile()?.fullName.trim();
        await SlotHoldModel.holdSlot(
          appointmentId: appointmentId,
          doctorName: safeStr(item['doctorName'], ''),
          date: newDate,
          time: newTime,
          patientName: (profileName != null && profileName.isNotEmpty)
              ? profileName
              : 'مريض',
        );
        await _syncCashRequests(appointmentId,
            newDate: newDate, newTime: newTime);
      } else {
        // موعد مؤكد اتنقل: شيل تذكرته القديمة من الطابور المشترك وخد رقم
        // جديد بنفس طريقة الدفع ونوع الزيارة — الرقم بيتحدث على الكارت
        // وعند الدكتور والمساعد. لو التذكرة القديمة مش موجودة (مفيش نت
        // مثلاً) منضيفش رقم جديد عشان منكررش الأرقام.
        final oldQn = (item['queueNumber'] as num?)?.toInt();
        if (oldQn != null) {
          try {
            final removed = await ClinicSyncService.removeQueueTicket(
              number: oldQn,
              patientName: _patientName(),
              doctorKey: ClinicSyncService.queueDoctorKey(
                  item['doctorId']?.toString()),
              dateIso: oldDateIso,
              patientId: item['patientId']?.toString(),
            );
            if (removed != null) {
              final newNumber = await ClinicSyncService.enqueuePatientRemote(
                patientName: _patientName(),
                payment: removed['payment']?.toString() ?? 'online',
                visitType: removed['visit_type']?.toString() ?? 'كشف جديد',
                fee: (removed['fee'] as num?)?.toInt() ??
                    ((item['consultationFee'] as num?) ?? 0).toInt(),
                doctorKey: ClinicSyncService.queueDoctorKey(
                    item['doctorId']?.toString()),
                dateIso: item['dateIso']?.toString(),
                patientId: item['patientId']?.toString(),
                appointmentMinutes:
                    ClinicSyncService.minutesOfTimeLabel(newTime),
              );
              if (newNumber != null) {
                item['queueNumber'] = newNumber;
                item['queueText'] = 'دورك الحالي: رقم $newNumber';
                item['totalQueueText'] = 'من $newNumber';
                item['progressValue'] =
                    ((newNumber - 1) / newNumber).toDouble();
              }
            }
          } catch (_) {}
        }
      }
      // المعاد القديم اتفتح: لو كان في يوم مكتمل/مقفول (عليه قائمة
      // انتظار)، بلّغ المساعد عشان تتيح المكان للناس المنتظرة
      await _notifyAssistantSlotFreed(
        appointmentId: appointmentId,
        doctorName: safeStr(item['doctorName'], ''),
        date: oldDate,
        time: oldTime,
        rescheduled: true,
        doctorId: safeStr(item['doctorId'], ''),
      );
    }
    await persistAll();
  }

  Future<void> leaveQueue(Map queueItem) async {
    activeQueues.removeWhere((item) => item['id'] == queueItem['id']);
    await persistAll();
    // شيل نفس الطلب من قايمة الانتظار الذكية المتزامنة (الدكتور/المساعد):
    // removeMyWaitlistEntry بتشيل طلبي أنا بس (بالـ uid، والاسم للطلبات
    // القديمة) وبتبعت الحذف للسيرفر عن طريق removed. قبل كده كنا بنشيل
    // الطلب من الكاش المحلي بس وبنرفع الباقي من غير removed، فدوكيومنت
    // الطلب كان بيفضل على Firestore والمساعد يفضل شايف الاسم في القائمة
    // الذكية. وكنا كمان بنشيل كل الطلبات اللي بنفس الدكتور واليوم، مش
    // طلبي أنا بس.
    try {
      await ClinicSyncService.removeMyWaitlistEntry(
        doctorName: safeStr(queueItem['doctorName'], ''),
        date: safeStr(queueItem['requestedDate'], ''),
      );
    } catch (_) {}
  }
}
