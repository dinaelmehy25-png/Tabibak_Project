import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:tabibak/core/services/clinic_sync_service.dart';
import 'package:tabibak/core/services/profile_photo_helper.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';
import 'package:tabibak/features/doctor/models/manage_schedule/schedule_model.dart';

/// نشر بيانات الدكتور (بروفايل + جدول مواعيد) على Firestore عشان يظهر في
/// دليل الأطباء وشاشة الحجز عند المرضى.
///
/// المصدر: نفس بيانات Hive اللي الشاشات بتحفظها:
///   box `HiveService.doctors` ← key `profile:<doctorKey>`  (شاشة تعديل البروفايل)
///   box `HiveService.doctors` ← key `schedule:<doctorKey>` (شاشة إدارة الجدول)
///
/// النتيجة بتتكتب في `clinics/main/doctors/doctor:<uid>` بنفس الشكل اللي
/// `PublishedDoctorsModel` بتاع المريض بيقراه:
///   id, name, title, specialty, price, address, photoBase64 (صورة البروفايل
///   مصغّرة)، workingWeekdays (الإثنين=1 .. الأحد=7), slotTimes, vacations
///
/// زيادة على كده بنخزن جوه نفس الدوكيومنت نسخة خام من البروفايل والجدول
/// (حقول `profile` و`schedule`) — المريض بيتجاهلها، لكن الدكتور لما يدخل من
/// جهاز تاني بنسحبهم منها زي ما هما بالظبط (pull).
///
/// بتتنادى تلقائيًا بعد كل حفظ في شاشتَي البروفايل والجدول، وفشلها صامت
/// (مفيش نت مثلاً) — النشر بيتعاد مع أول حفظ جاي.
abstract final class DoctorPublishModel {
  /// مفتاح الدكتور الحالي: uid بتاع Firebase Auth لو عامل دخول، وإلا 'me'
  /// (الوضع القديم قبل ما الـ auth يتربط — نفس فكرة patient:me).
  static String get doctorKey =>
      FirebaseAuth.instance.currentUser?.uid ?? 'me';

  /// id الدوكيومنت المنشور لكل دكتور. بقى مربوط بالـ uid عشان لو دكتورين
  /// سجلوا من نفس التطبيق كل واحد يكتب على دوكيومنت لوحده وميمسحوش بعض.
  static String get publishedId => 'doctor:$doctorKey';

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
      // نسخة خام بتحتفظ بكل تفاصيل البروفايل والجدول — بتتستخدم في pull
      // لما الدكتور يدخل من جهاز تاني. المريض بيقرا الحقول اللي فوق بس.
      'profile': profile?.toMap(),
      'schedule': schedule?.toMap(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  /// قراءة البروفايل والجدول من Hive ونشرهم (فشل صامت).
  static Future<void> publish() async {
    try {
      final box = HiveService.box(HiveService.doctors);

      DoctorProfileModel? profile;
      final rawProfile = box.get('profile:$doctorKey');
      if (rawProfile is Map) {
        profile = DoctorProfileModel.fromMap(
            Map<String, dynamic>.from(rawProfile));
      }

      ScheduleModel? schedule;
      final rawSchedule = box.get('schedule:$doctorKey');
      if (rawSchedule is Map) {
        schedule =
            ScheduleModel.fromMap(Map<String, dynamic>.from(rawSchedule));
      }

      final doc = buildDoc(profile, schedule);
      if (doc == null) return;

      // صورة البروفايل (المتحفوظة في Hive) بتتنشر مع البيانات عشان تظهر
      // للمرضى في الدليل وشاشة البروفايل. فشل الترميز أو مفيش صورة = نص فاضي
      // (عشان شيل الصورة من جهاز يشيلها من عند المرضى كمان).
      final rawPhoto = box.get('photo:$doctorKey');
      doc['photoBase64'] = await ProfilePhotoHelper.encodeBytes(
              rawPhoto is Uint8List ? rawPhoto : null) ??
          '';

      // بنحدّث دوكيومنت الدكتور ده بس (upsert بدمج merge) من غير ما نعيد
      // كتابة الكولكشن كلها من الكاش المحلي. الطريقة القديمة (pushDoctors
      // بالكاش) كانت بترجّع نسخة قديمة مكان الأحدث وتمسح أي دوكيومنت مش في
      // الكاش — وده اللي كان بيضيّع صورة البروفايل المنشورة من جهاز تاني.
      await ClinicSyncService.upsertDoctorDoc(publishedId, doc);

      // نفتكر آخر نسخة نشرناها عشان pull ميكتبش على داتا أحدث محليًا.
      await box.put('published_at:$doctorKey', doc['updatedAt']);
    } catch (e) {
      debugPrint('PUBLISH doctor: $e');
    }
  }

  /// سحب بروفايل وجدول الدكتور من Firestore إلى Hive — بتتنادى عند تسجيل
  /// الدخول (ولو شاشة البروفايل/الجدول اتفتحت على جهاز فاضي).
  ///
  /// بتكتب بس لو النسخة المنشورة أحدث من آخر نسخة نشرناها أو سحبناها على
  /// الجهاز ده، عشان متمسحش تعديل محلي لسه متنشرش. بترجّع true لو كتبت.
  static Future<bool> pull() async {
    try {
      final key = doctorKey;
      if (key == 'me') return false; // مفيش دخول، مفيش دوكيومنت شخصي

      final doc = await ClinicSyncService.fetchDoctorDoc(publishedId);
      if (doc == null) return false;

      final remoteStamp = doc['updatedAt']?.toString() ?? '';
      final box = HiveService.box(HiveService.doctors);
      final markerKey = 'published_at:$key';
      final localStamp = box.get(markerKey)?.toString() ?? '';
      if (remoteStamp.isNotEmpty && remoteStamp == localStamp) return false;

      var wrote = false;
      final profile = doc['profile'];
      if (profile is Map) {
        await box.put('profile:$key', Map<String, dynamic>.from(profile));
        wrote = true;
      }
      final schedule = doc['schedule'];
      if (schedule is Map) {
        await box.put('schedule:$key', Map<String, dynamic>.from(schedule));
        wrote = true;
      }
      // صورة البروفايل: بنرجّعها من النسخة المنشورة بس لو فيها صورة فعلًا.
      // القيمة الفاضية ممكن توصل من نسخة ناقصة أو جهاز فقد صورته المحلية،
      // فممنمسحش الصورة المحلية السليمة بسببها — مسح الصورة بيتم محليًا
      // بس لما الدكتور يشيلها بنفسه (ووقتها النشر بيبعت القيمة الفاضية
      // للمرضى عادي).
      if (doc.containsKey('photoBase64')) {
        final photoBytes =
            ProfilePhotoHelper.decode(doc['photoBase64']?.toString());
        if (photoBytes != null) {
          await box.put('photo:$key', photoBytes);
          wrote = true;
        }
      }
      if (wrote && remoteStamp.isNotEmpty) {
        await box.put(markerKey, remoteStamp);
      }
      return wrote;
    } catch (e) {
      debugPrint('PULL doctor: $e');
      return false;
    }
  }
}
