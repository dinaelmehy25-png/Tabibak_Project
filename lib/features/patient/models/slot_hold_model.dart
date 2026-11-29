import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';

/// حجز المعاد مؤقتًا (slot hold): أول ما المريض يأكد الحجز — دفع في العيادة
/// أو أونلاين — المعاد يتقفل له 10 دقائق على كل الأجهزة (Firestore)، لحد ما
/// الدفع/التأكيد يخلص. لو الـ 10 دقائق عدّوا من غير تأكيد، المعاد يتفتح تاني.
class SlotHoldModel {
  SlotHoldModel._();

  static const int holdMinutes = 10;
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

  /// يقفل المعاد للمريض ده لمدة [holdMinutes] دقائق ويزامنه مع كل الأجهزة.
  static Future<void> holdSlot({
    required String appointmentId,
    required String doctorName,
    required String date,
    required String time,
    required String patientName,
  }) async {
    final box = HiveService.box(HiveService.appointments);
    final now = DateTime.now();
    // ينضّف المنتهي وأي حجز قديم لنفس الموعد قبل الإضافة
    final list = [
      for (final e in List.from(box.get(_key, defaultValue: const []) as List))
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
      'createdAt': now.toIso8601String(),
      'expiresAt':
          now.add(const Duration(minutes: holdMinutes)).toIso8601String(),
    });
    await box.put(_key, list);
    await ClinicSyncService.pushSlotHolds(list);
  }

  /// يشيل الحجز المؤقت للموعد ده (بعد تأكيد الدفع أو عند الإلغاء).
  static Future<void> releaseHold(String appointmentId) async {
    final box = HiveService.box(HiveService.appointments);
    final list = [
      for (final e in List.from(box.get(_key, defaultValue: const []) as List))
        if (e is Map && e['appointmentId']?.toString() != appointmentId)
          Map<String, dynamic>.from(e),
    ];
    await box.put(_key, list);
    await ClinicSyncService.pushSlotHolds(list);
  }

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
    // حجز مؤقت ساري لحد تاني
    for (final h in activeHolds()) {
      if (h['appointmentId']?.toString() == excludeAppointmentId) continue;
      if (h['doctorName'] == doctorName &&
          h['date'] == date &&
          h['time'] == time) {
        return true;
      }
    }
    return false;
  }
}
