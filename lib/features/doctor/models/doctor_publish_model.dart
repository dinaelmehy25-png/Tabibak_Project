import 'package:flutter/foundation.dart';

import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';
import 'package:tabibak/features/doctor/models/manage_schedule/schedule_model.dart';

/// نشر بيانات الدكتور (بروفايل + جدول مواعيد) على Firestore عشان يظهر في
/// دليل الأطباء وشاشة الحجز عند المرضى.
///
/// المصدر: نفس بيانات Hive اللي الشاشات بتحفظها:
///   box `HiveService.doctors` ← key `profile:me`  (شاشة تعديل البروفايل)
///   box `HiveService.doctors` ← key `schedule:me` (شاشة إدارة الجدول)
///
/// النتيجة بتتكتب في `clinics/main/doctors/doctor:me` بنفس الشكل اللي
/// `PublishedDoctorsModel` بتاع المريض بيقراه:
///   id, name, title, specialty, price, address,
///   workingWeekdays (الإثنين=1 .. الأحد=7), slotTimes, vacations
///
/// بتتنادى تلقائيًا بعد كل حفظ في شاشتَي البروفايل والجدول، وفشلها صامت
/// (مفيش نت مثلاً) — النشر بيتعاد مع أول حفظ جاي.
abstract final class DoctorPublishModel {
  /// id ثابت للدكتور لحد ما الـ auth يتوصل (نفس فكرة patient:me).
  static const publishedId = 'doctor:me';

  /// تحويل مفتاح اليوم في الجدول لرقم DateTime.weekday.
  static const _weekdayOfKey = <String, int>{
    'mon': 1,
    'tue': 2,
    'wed': 3,
    'thu': 4,
    'fri': 5,
    'sat': 6,
    'sun': 7,
  };

  /// رقم DateTime.weekday لمفتاح يوم الجدول (sat/sun/...)، أو 0 لو مفتاح غريب.
  static int weekdayOfKey(String key) => _weekdayOfKey[key] ?? 0;

  /// "960" دقيقة من نص الليل → "04:00 م".
  static String hm(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final suffix = h < 12 ? 'ص' : 'م';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $suffix';
  }

  /// بناء دوكيومنت النشر من البروفايل والجدول (null لو الاتنين مش موجودين).
  static Map<String, dynamic>? buildDoc(
    DoctorProfileModel? profile,
    ScheduleModel? schedule,
  ) {
    if (profile == null && schedule == null) return null;

    // أيام الشغل المفتوحة (أرقام weekday).
    final weekdays = <int>{
      for (final d in schedule?.days ?? const <WorkDayModel>[])
        if (d.open) weekdayOfKey(d.key),
    }..remove(0);

    // المواعيد: اتحاد شرائح كل الأيام المفتوحة (بداية كل كشف)، مرتبة.
    final slotMinutes = <int>{};
    if (schedule != null) {
      for (final d in schedule.days) {
        if (!d.open || d.end <= d.start) continue;
        for (var t = d.start; t < d.end; t += schedule.duration) {
          slotMinutes.add(t);
        }
      }
    }
    final sortedSlots = slotMinutes.toList()..sort();

    // الإجازات (yyyy-mm-dd) — المريض بيشوف اليوم ده «إجازة» ومفيش حجز فيه.
    String iso(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    return <String, dynamic>{
      'id': publishedId,
      'name': profile?.name ?? '',
      'title': profile?.degree ?? '',
      'specialty': profile?.specialty ?? '',
      'price': profile?.consultationFee ?? 0,
      'address': profile?.clinicAddress ?? '',
      'workingWeekdays': weekdays.toList()..sort(),
      'slotTimes': [for (final t in sortedSlots) hm(t)],
      'vacations': [for (final v in schedule?.vacations ?? const <VacationModel>[]) iso(v.date)],
      'maxPatientsPerDay': schedule?.maxPatients ?? 0,
    };
  }

  /// قراءة البروفايل والجدول من Hive ونشرهم (فشل صامت).
  static Future<void> publish() async {
    try {
      final box = HiveService.box(HiveService.doctors);

      DoctorProfileModel? profile;
      final rawProfile = box.get('profile:me');
      if (rawProfile is Map) {
        profile = DoctorProfileModel.fromMap(
            Map<String, dynamic>.from(rawProfile));
      }

      ScheduleModel? schedule;
      final rawSchedule = box.get('schedule:me');
      if (rawSchedule is Map) {
        schedule =
            ScheduleModel.fromMap(Map<String, dynamic>.from(rawSchedule));
      }

      final doc = buildDoc(profile, schedule);
      if (doc == null) return;

      // دمج مع باقي الدكاترة المنشورين (الكاش المحلي من السينك) بدل ما
      // نمسحهم: pushDoctors بتستبدل الكولكشن كله.
      final cached = HiveService.box(HiveService.appointments)
          .get('published_doctors');
      final others = <Map<String, dynamic>>[
        if (cached is List)
          for (final e in cached)
            if (e is Map && e['id']?.toString() != publishedId)
              Map<String, dynamic>.from(e),
      ];
      await ClinicSyncService.pushDoctors([...others, doc]);
    } catch (e) {
      debugPrint('PUBLISH doctor: $e');
    }
  }
}
