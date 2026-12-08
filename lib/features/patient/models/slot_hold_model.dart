import 'package:firebase_auth/firebase_auth.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';

/// حجز المعاد مؤقتًا (slot hold): أول ما المريض يأكد الحجز — دفع في العيادة
/// أو أونلاين — المعاد يتقفل له 10 دقائق على كل الأجهزة (Firestore)، لحد ما
/// الدفع/التأكيد يخلص. لو الـ 10 دقائق عدّوا من غير تأكيد، المعاد يتفتح تاني.
class SlotHoldModel {
  SlotHoldModel._();

  static const int holdMinutes = 10;

  /// مدة الحجز المؤقت لطلب الدفع في العيادة (بانتظار رد المساعد).
  static const int clinicHoldMinutes = 15;
  static const String _key = 'slot_holds';

  static bool _expired(Map e, DateTime now) {
    final t = DateTime.tryParse(e['expiresAt']?.toString() ?? '');
    return t == null || !t.isAfter(now);
  }

  /// الحجوزات المؤقتة السارية دلوقتي (المتزامنة من Firestore).
  static List<Map<String, dynamic>> activeHolds() {
    final raw = HiveService.box(HiveService.appointments)
        .get(_key, defaultValue: const []);
    final now = DateTime.now();
    return [
      for (final e in List.from(raw as List))
        if (e is Map && !_expired(e, now)) Map<String, dynamic>.from(e),
    ];
  }

  /// عروض قائمة الانتظار اللي مهلتها خلصت ومحدش أكدها (القفل اللي
  /// appointmentId بتاعه 'offer-...'). كل الأجهزة بتقراها من نفس الـ box
  /// المتزامن، فأي جهاز يقدر يكمّل السلسلة للي بعده.
  static List<Map<String, dynamic>> expiredOffers() {
    final raw = HiveService.box(HiveService.appointments)
        .get(_key, defaultValue: const []);
    final now = DateTime.now();
    return [
      for (final e in List.from(raw as List))
        if (e is Map &&
            e['appointmentId']?.toString().startsWith('offer-') == true &&
            _expired(e, now))
          Map<String, dynamic>.from(e),
    ];
  }

  /// أقصى عمر لسجل سلسلة العروض لنفس المعاد: بعد كده السلسلة تبدأ من
  /// الأول تاني (مريض فضل مستني ساعات مش معقول يتقفل عليه العرض للأبد).
  static const Duration offerChainWindow = Duration(hours: 2);

  static bool _withinChainWindow(Map e, DateTime now) {
    final t = DateTime.tryParse(e['createdAt']?.toString() ?? '');
    if (t == null) return true;
    return now.difference(t) <= offerChainWindow;
  }

  /// كل أقفال العروض لنفس المعاد (سارية أو منتهية) خلال آخر ساعتين — ده
  /// سجل سلسلة العروض: مين اتقدمله العرض، ومين قبله. السجل بيتمشي مع كل
  /// قفل جديد في extra (offeredBefore) فبيتزامن على كل الأجهزة عبر
  /// slot_holds، مش على إشعارات حساب واحد بس.
  static List<Map<String, dynamic>> offersFor({
    required String doctorName,
    required String date,
    required String time,
  }) {
    final raw = HiveService.box(HiveService.appointments)
        .get(_key, defaultValue: const []);
    final now = DateTime.now();
    return [
      for (final e in List.from(raw as List))
        if (e is Map &&
            e['appointmentId']?.toString().startsWith('offer-') == true &&
            e['doctorName'] == doctorName &&
            e['date'] == date &&
            e['time'] == time &&
            _withinChainWindow(e, now))
          Map<String, dynamic>.from(e),
    ];
  }

  /// يقفل المعاد للمريض ده لمدة [holdMinutes] دقائق ويزامنه مع كل الأجهزة.
  static Future<void> holdSlot({
    required String appointmentId,
    required String doctorName,
    required String date,
    required String time,
    required String patientName,
    String? patientId,
    int minutes = holdMinutes,
    Map<String, dynamic> extra = const {},
  }) async {
    final box = HiveService.box(HiveService.appointments);
    final now = DateTime.now();
    final before = List.from(box.get(_key, defaultValue: const []) as List);
    // ينضّف المنتهي وأي حجز قديم لنفس الموعد قبل الإضافة
    final list = [
      for (final e in before)
        if (e is Map &&
            !_expired(e, now) &&
            e['appointmentId']?.toString() != appointmentId)
          Map<String, dynamic>.from(e),
    ];
    list.add({
      'id': 'hold_$appointmentId',
      'appointmentId': appointmentId,
      'doctorName': doctorName,
      'date': date,
      'time': time,
      'patientName': patientName,
      // حساب صاحب الحجز (uid) لما يكون متاح: الاستثناء في isSlotTaken
      // بيبقى بالحساب مش بالاسم
      if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
      'createdAt': now.toIso8601String(),
      'expiresAt': now.add(Duration(minutes: minutes)).toIso8601String(),
      ...extra,
    });
    await box.put(_key, list);
    await ClinicSyncService.pushSlotHolds(list,
        removed: ClinicSyncService.removedBetween(before, list));
  }

  /// يشيل الحجز المؤقت للموعد ده (بعد تأكيد الدفع أو عند الإلغاء).
  static Future<void> releaseHold(String appointmentId) async {
    final box = HiveService.box(HiveService.appointments);
    final before = List.from(box.get(_key, defaultValue: const []) as List);
    final list = [
      for (final e in before)
        if (e is Map && e['appointmentId']?.toString() != appointmentId)
          Map<String, dynamic>.from(e),
    ];
    await box.put(_key, list);
    await ClinicSyncService.pushSlotHolds(list,
        removed: ClinicSyncService.removedBetween(before, list));
  }

  /// مدة قفل المعاد بعد ما الحجز يخلص. ١٤ يوم بتغطي نافذة الأيام السبعة
  /// اللي شاشة الحجز بتعرضها، وبعدها القفل بيقع لوحده.
  static const int bookedDays = 14;

  /// المعاد بقى محجوز فعليًا (دفع تم، أو طلب حجز اتبعت للعيادة): بنحوّل
  /// القفل المؤقت لقفل ثابت (booked) بيتزامن على كل الأجهزة، عشان محدش
  /// يشوف المعاد متاح تاني بعد ما اتحجز.
  static Future<void> bookSlot({
    required String appointmentId,
    required String doctorName,
    required String date,
    required String time,
    required String patientName,
    String? patientId,
    Map<String, dynamic> extra = const {},
  }) =>
      holdSlot(
        appointmentId: appointmentId,
        doctorName: doctorName,
        date: date,
        time: time,
        patientName: patientName,
        patientId: patientId,
        minutes: bookedDays * 24 * 60,
        extra: {'booked': true, ...extra},
      );

  /// هل المعاد ده محجوز؟ (موعد مؤكد لحد، أو حجز مؤقت ساري لحد تاني)
  static bool isSlotTaken({
    required String doctorName,
    required String date,
    required String time,
    String? excludeAppointmentId,
  }) {
    // موعد مؤكد (اتأكد بالدفع وله رقم طابور) لنفس الدكتور/اليوم/الساعة
    for (final raw in HiveService.getUpcomingAppointments()) {
      if (raw is! Map) continue;
      if (raw['id']?.toString() == excludeAppointmentId) continue;
      if (raw['hasQueue'] == true &&
          raw['doctorName'] == doctorName &&
          (raw['dateText'] ?? raw['dateTimeText']) == date &&
          raw['timeText'] == time) {
        return true;
      }
    }
    // مواعيد المريض نفسه المعلقة (مش مؤكدة): حجزه المؤقت بتاعه هو، فمش بيقفل عليه
    final myPendingIds = {
      for (final raw in HiveService.getUpcomingAppointments())
        if (raw is Map && raw['hasQueue'] != true) raw['id']?.toString(),
    };
    // حجز مؤقت ساري بتاعي أنا (عرض «موعد متاح» جالي من قائمة الانتظار):
    // المعاد متقفل ليا أنا، فمش المفروض يقفل عليّا — بس يفضل مقفول على غيري.
    // المقارنة بالـ uid لما يكون الحجز متسجل بحساب، وبالاسم للحجوزات القديمة
    // (قبل ربط الـ auth) — كده اسمين متشابهين بحسابين مختلفين متحتارش.
    final myName = HiveService.getPatientProfile()?.fullName.trim() ?? '';
    final myId = FirebaseAuth.instance.currentUser?.uid ?? '';
    // حجز مؤقت ساري لحد تاني
    for (final h in activeHolds()) {
      if (h['appointmentId']?.toString() == excludeAppointmentId) continue;
      if (myPendingIds.contains(h['appointmentId']?.toString())) continue;
      final hid = h['patientId']?.toString().trim() ?? '';
      if (hid.isNotEmpty) {
        if (myId.isNotEmpty && hid == myId) continue;
      } else if (myName.isNotEmpty &&
          h['patientName']?.toString().trim() == myName) {
        continue;
      }
      if (h['doctorName'] == doctorName &&
          h['date'] == date &&
          h['time'] == time) {
        return true;
      }
    }
    return false;
  }
}
