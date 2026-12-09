import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/services/clinic_sync_service.dart';
import '../../../core/storage/hive_service.dart';
import '../../doctor/models/doctor_publish_model.dart';
import '../models/user_model.dart';
import '../../../core/localization/locale_cubit.dart';

/// أدوات الجلسة المشتركة بين كيوبتات الأوث (دخول، تسجيل، خروج).
/// مش كيوبت: مبتعملش emit، بترجع نتيجة والكيوبت هو اللي يعرض الحالة.
class AuthSessionHelper {
  AuthSessionHelper({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  final GoogleSignIn googleSignIn = GoogleSignIn();

  /// بتقفل جلسة Firebase وبتمسح الجلسة المحلية (Hive) قبل ما نعرض نتيجة.
  /// بترجع null لو الاتنين نجحوا، ولو فشل أي واحد بترجع نص الرسالة
  /// (نفس الرسالة + سبب الفشل) والكيوبت يبعته AuthFailure.
  Future<String?> endAuthSession(String resultMessage) async {
    final signedOut = await clearGoogleSession();

    var wiped = true;
    try {
      await HiveService.logout();
    } catch (e) {
      wiped = false;
      debugPrint('_endAuthSession HiveService.logout: $e');
    }

    if (signedOut && wiped) return null;

    return '$resultMessage\n'
        '${signedOut ? LocaleCubit.strings.errLocalWipeRetry : LocaleCubit.strings.errSignOutRetry}';
  }

  /// خروج من Auth ثم من جلسات Google و Facebook (من غير مسح الحساب).
  /// بترجع true لو Firebase signOut نجح. فشل جلسات المزوّد بيتسجّل بس.
  /// الاستخدام من الحالات اللي بتعرض نتيجة: عن طريق [_endAuthSession].
  Future<bool> clearGoogleSession() async {
    var ok = true;

    try {
      await _auth.signOut();
    } catch (e) {
      ok = false;
      debugPrint('clearGoogleSession auth.signOut: $e');
    }

    await signOutProviders();

    return ok;
  }

  /// جلسات المزوّدين (Google/Facebook) بس، كل واحدة مستقلة عن التانية.
  Future<void> signOutProviders() async {
    try {
      await googleSignIn.signOut();
    } catch (e) {
      debugPrint('google signOut: $e');
    }

    try {
      await FacebookAuth.instance.logOut();
    } catch (e) {
      debugPrint('facebook logOut: $e');
    }
  }

  // ---------------- حفظ بيانات الجلسة في Hive ----------------

  Future<void> saveSession(
      UserModel user, {
        bool remember = true,
      }) async {
    await HiveService.saveRole(user.role);
    await HiveService.saveRemember(remember);
    // الاسم بيتحفظ لكل الأدوار (بيتستخدم في الهوم وفي اسم الدكتور بالدعوة)
    await HiveService.saveProfile(name: user.name);

    await HiveService.box(HiveService.users).put(user.uid, user.toMap());

    await _backfillEmailReservation(user);

    // المساعد: نحفظ الطبيب المرتبط بيه محليًا (فشل القراءة مش بيوقف الدخول)
    if (user.role == UserRole.assistant) {
      try {
        final snap = await _db.collection('assistants').doc(user.uid).get();
        final d = snap.data();
        if (d != null) {
          await HiveService.saveAssistantDoctor(
            doctorId: (d['doctorId'] ?? '').toString(),
            doctorName: (d['doctorName'] ?? '').toString(),
          );
        }
      } catch (e) {
        debugPrint('assistant link read skipped: $e');
      }
    }

    // الدكتور: نسحب بروفايله وجدوله المنشورين من Firestore، عشان لو دخل
    // من جهاز جديد يلاقي بياناته (فشلها صامت ومش بيوقف الدخول).
    if (user.role == UserRole.doctor) {
      unawaited(DoctorPublishModel.pull());
    }

    // الـ listeners اتوصلت قبل الدخول بالمفاتيح القديمة ('me'): بنعيد
    // تشغيلها عشان استعلامات المريض وقنوات الإشعارات تتقفل على الـ uid.
    unawaited(ClinicSyncService.restart());
  }

  // ---------------- حجز الإيميل (emails/{email}) ----------------

  // مفتاح الحجز: الإيميل بحروف صغيرة بعد التقليم. أي إيميل فيه "/" مش
  // بيشتغل كمسار، فالتسجيل بيفشل بدل ما يتكتب غلط.
  DocumentReference<Map<String, dynamic>> emailReservationRef(String email) =>
      _db.collection('emails').doc(email.trim().toLowerCase());

  // الحسابات القديمة (قبل الحجز) بتحجز إيميلها أول ما صاحبها يدخل.
  // permission-denied معناها الإيميل محجوز لحساب تاني أو الحجز موجود
  // أصلاً، وفي الحالتين مفيش حاجة تتعمل. أي خطأ تاني مش بيوقف الدخول.
  Future<void> _backfillEmailReservation(UserModel user) async {
    try {
      await emailReservationRef(user.email).set({'uid': user.uid});
    } catch (e) {
      debugPrint('email reservation backfill skipped: $e');
    }
  }
}
