import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../../../../core/constants/user_role.dart';
import '../../models/register_request.dart';
import '../../models/user_model.dart';
import '../auth_messages.dart';
import '../auth_session_helper.dart';
import 'register_state.dart';

// رسالة خطأ مخصصة
class _Msg implements Exception {
  _Msg(this.text);

  final String text;
}

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    Dio? dio,
    AuthSessionHelper? session,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _dio = dio ?? Dio(),
        _session = session ?? AuthSessionHelper(auth: auth, db: db),
        super(const RegisterInitial());

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final Dio _dio;
  final AuthSessionHelper _session;

  // حساب التسجيل الاجتماعي (Google/Facebook) اللي startXRegistration رجّعه
  // ولسه ملوش ملف شخصي. الإلغاء مربوط بنفس الـ uid ده بس.
  String? _pendingSocialUid;

  // true طول ما registerWithGoogle شغّالة (الحفظ شغال). أي إلغاء في الفترة دي
  // بيتأجل لحد ما الحفظ يخلص، عشان الحساب ميتمسحش والكتابة لسه ماشية.
  bool _socialSaving = false;
  bool _cancelAfterSave = false;

  // بتتحدّث لحظة ما كتابة الملف الشخصي (set/batch) تنجح، قبل أي حاجة تانية
  // (Hive أو الواجهة). ده المعيار الوحيد لـ "الحساب اتكمّل" في الإلغاء المؤجل.
  bool _profileCommitted = false;

  // Cloudinary
  static const String _cloudName = 'xcwjqr1v';
  static const String _uploadPreset = 'tabibak_cards';

  // لازم يكون مش const عشان نفس الرسالة مرتين ورا بعض تتعرض تاني
  void _fail(String message) => emit(RegisterFailure(message));

  // ---------------- تسجيل الدخول باستخدام Facebook ----------------

  /// تسجيل فيسبوك في Firebase. بترجع null لو المستخدم لغى أو حصل خطأ
  /// (والحالة اتبعتت بالفعل).
  Future<User?> _signInWithFacebook(String tag) async {
    final result = await FacebookAuth.instance.login(
      permissions: ['public_profile', 'email'],
    );

    if (result.status == LoginStatus.cancelled) {
      emit(const RegisterInitial());
      return null;
    }

    if (result.status != LoginStatus.success || result.accessToken == null) {
      debugPrint('$tag Facebook status: ${result.status} ${result.message}');
      _fail('تعذر تسجيل الدخول بفيسبوك، حاول مرة أخرى');
      return null;
    }

    final credential = FacebookAuthProvider.credential(
      result.accessToken!.tokenString,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final firebaseUser = userCredential.user;

    if (firebaseUser == null) {
      throw Exception('Facebook authentication failed');
    }

    return firebaseUser;
  }

  // ---------------- إنشاء حساب جديد بالإيميل ----------------

  Future<void> register(RegisterRequest req) async {
    emit(const RegisterLoading());

    User? created;

    // بعد ما مستند المستخدم يتحفظ بنجاح مننفعش نمسح حساب Auth بتاعه
    var profileSaved = false;

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: req.email.trim(),
        password: req.password,
      );

      created = cred.user;

      if (created == null) {
        _fail('تعذر إنشاء الحساب');
        return;
      }

      // المساعد لازم يكون مدعو من طبيب: بنقرأ الدعوة المرتبطة بإيميله.
      // لو مفيش دعوة، الحساب اللي اتعمل في Auth بيتمسح برسالة واضحة.
      Map<String, dynamic>? invite;
      if (req.role == UserRole.assistant) {
        invite = await _readInvite(req.email);
        if (invite == null) throw _Msg(_noInviteMsg);
      }

      // رفع كارنيه الطبيب
      String? cardUrl;

      if (req.role == UserRole.doctor) {
        if (req.syndicateCard == null) {
          throw _Msg('يُرجى رفع بطاقة النقابة');
        }

        cardUrl = await _uploadCard(req.syndicateCard!);
      }

      final user = UserModel(
        uid: created.uid,
        name: req.name.trim(),
        email: req.email.trim(),
        age: req.age,
        gender: req.gender,
        role: req.role,
        isApproved: req.role != UserRole.doctor,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        specialty: req.specialty,
        degree: req.degree,
        licenseNumber: req.licenseNumber,
        yearsOfExperience: req.yearsOfExperience,
        syndicateCardUrl: cardUrl,
      );

      // كتابة ذرّية: الملف الشخصي + حجز الإيميل (+ ربط المساعد بالطبيب ومسح الدعوة)
      // ينجحوا مع بعض أو يفشلوا مع بعض. لو الإيميل محجوز لحساب تاني
      // أو كود المساعد غلط، الـ Rules بترفض الـ batch كله (permission-denied).
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(created.uid), user.toMap());
      batch.set(_session.emailReservationRef(user.email), {'uid': created.uid});
      if (req.role == UserRole.assistant && invite != null) {
        _addAssistantLink(batch, created.uid, user, invite);
      }
      try {
        await batch.commit();
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          throw _Msg(req.role == UserRole.assistant
              ? 'تعذر ربط حسابك بالدعوة، أو البريد الإلكتروني مستخدم بحساب آخر'
              : 'هذا البريد الإلكتروني مستخدم بحساب آخر');
        }
        rethrow;
      }

      profileSaved = true;

      // الطبيب ينتظر الموافقة
      if (!user.isApproved) {
        await _auth.signOut();

        emit( RegisterPendingApproval());
        return;
      }

      await _session.saveSession(user);

      emit(RegisterSuccess(user));
    } on _Msg catch (e) {
      _fail(await _failedRegistrationMessage(created, profileSaved, e.text));
    } on FirebaseAuthException catch (e) {
      debugPrint('register FirebaseAuthException: ${e.code}');
      _fail(await _failedRegistrationMessage(
        created,
        profileSaved,
        authMessage(e.code),
      ));
    } catch (e) {
      debugPrint('register error: $e');
      _fail(await _failedRegistrationMessage(
        created,
        profileSaved,
        'حدث خطأ أثناء التسجيل، يُرجى المحاولة مرة أخرى',
      ));
    }
  }

  // ---------------- بدء التسجيل باستخدام Google ----------------

  Future<User?> startGoogleRegistration() async {
    emit(const RegisterLoading());

    try {
      final googleUser = await _session.googleSignIn.signIn();

      if (googleUser == null) {
        emit(const RegisterInitial());
        return null;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        throw Exception('Google authentication failed');
      }

      final snap = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get(const GetOptions(source: Source.server));

      if (snap.exists) {
        // حساب كامل موجود، نطلع منه بس من غير ما نمسحه
        if (!await _endAuthSession(
            'هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول')) {
          return null;
        }

        _fail('هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول');
        return null;
      }

      _pendingSocialUid = firebaseUser.uid;

      emit(const RegisterInitial());

      return firebaseUser;
    } on FirebaseAuthException catch (e) {
      debugPrint('startGoogleRegistration FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code));
      return null;
    } catch (e) {
      debugPrint('startGoogleRegistration error: $e');
      _fail('حدث خطأ أثناء الاتصال بحساب Google');
      return null;
    }
  }

  // ---------------- بدء التسجيل باستخدام Facebook ----------------

  /// إيميل فيسبوك من Graph API لما Firebase يرجّع user.email فاضي.
  /// بترجع null لو مفيش إيميل أو حصل خطأ. التوكن مبيتطبعش.
  Future<String?> facebookGraphEmail() async {
    try {
      final data = await FacebookAuth.instance.getUserData(fields: 'email,name');
      final email = data['email'];
      return email is String && email.trim().isNotEmpty ? email.trim() : null;
    } catch (_) {
      return null;
    }
  }

  /// نفس startGoogleRegistration. بعدها كمّلي التسجيل بنفس registerWithGoogle
  /// (اسمها قديم لكنها شغالة على أي حساب Firebase مسجل دخول حالياً).
  Future<User?> startFacebookRegistration() async {
    emit(const RegisterLoading());

    try {
      final firebaseUser = await _signInWithFacebook('startFacebookRegistration');

      if (firebaseUser == null) return null;

      final snap = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get(const GetOptions(source: Source.server));

      if (snap.exists) {
        // حساب كامل موجود، نطلع منه بس من غير ما نمسحه
        if (!await _endAuthSession(
            'هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول')) {
          return null;
        }

        _fail('هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول');
        return null;
      }

      _pendingSocialUid = firebaseUser.uid;

      emit(const RegisterInitial());

      return firebaseUser;
    } on FirebaseAuthException catch (e) {
      debugPrint('startFacebookRegistration FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code));
      return null;
    } catch (e) {
      debugPrint('startFacebookRegistration error: $e');
      _fail('حدث خطأ أثناء الاتصال بحساب فيسبوك');
      return null;
    }
  }

  // ---------------- إلغاء التسجيل باستخدام Google ----------------

  /// تُنادى لما المستخدم يخرج من شاشة التسجيل قبل ما يكمل.
  /// بتمسح حساب Auth الناقص (اللي ملوش مستند)، ومبتلمسش حساب مكتمل.
  Future<void> cancelGoogleRegistration() async {
    final u = _auth.currentUser;

    if (u == null) {
      await _session.signOutProviders();
      return;
    }

    // مربوط بالحساب اللي بدأ التسجيل هنا: أي جلسة تانية متتلمسش
    if (_pendingSocialUid == null || u.uid != _pendingSocialUid) return;

    // الحفظ شغال: منمسحش الحساب وسط الكتابة. بنأجّل الإلغاء لحد ما
    // registerWithGoogle تخلص، ولو نجحت الإلغاء بيتسقط.
    if (_socialSaving) {
      _cancelAfterSave = true;
      return;
    }

    _pendingSocialUid = null;
    await _deleteIncompleteAccount(u);
  }

  // ---------------- إكمال التسجيل باستخدام Google ----------------

  Future<void> registerWithGoogle(RegisterRequest req) async {
    if (_socialSaving) return; // ضغطة مكررة أثناء الحفظ

    _socialSaving = true;
    _profileCommitted = false;

    try {
      await _registerSocialProfile(req);
    } finally {
      _socialSaving = false;
    }

    final saved = _profileCommitted;

    if (saved) {
      _pendingSocialUid = null;
      _cancelAfterSave = false;
    } else if (_cancelAfterSave) {
      // المستخدمة خرجت من الشاشة أثناء الحفظ وفشل: دلوقتي الإلغاء آمن
      _cancelAfterSave = false;
      await cancelGoogleRegistration();
    }
  }

  /// حالة الكتابة الفعلية بتتتبّع في [_profileCommitted] مش في القيمة المرجعة.
  Future<void> _registerSocialProfile(RegisterRequest req) async {
    emit(const RegisterLoading());

    try {
      final created = _auth.currentUser;

      if (created == null) {
        _fail('انتهت جلسة Google، يُرجى المحاولة مرة أخرى');
        return;
      }

      // الجلسة لازم تبقى نفس الحساب اللي بدأ التسجيل هنا، وإلا مش هنكتب
      // ملف شخصي على حساب تاني.
      if (created.uid != _pendingSocialUid) {
        _fail('انتهت جلسة التسجيل، يُرجى البدء من جديد');
        return;
      }

      // التأكد أن الحساب غير مسجل بالفعل
      final existingUser = await _db
          .collection('users')
          .doc(created.uid)
          .get(const GetOptions(source: Source.server));

      if (existingUser.exists) {
        if (!await _endAuthSession('هذا الحساب مسجل بالفعل')) return;

        _fail('هذا الحساب مسجل بالفعل');
        return;
      }

      // المساعد لازم يكون مدعو من طبيب (نفس منطق register()).
      Map<String, dynamic>? invite;
      if (req.role == UserRole.assistant) {
        invite = await _readInvite(created.email ?? req.email);
        if (invite == null) {
          if (!await _endAuthSession(_noInviteMsg)) return;
          _fail(_noInviteMsg);
          return;
        }
      }

      // رفع كارنيه الطبيب
      String? cardUrl;

      if (req.role == UserRole.doctor) {
        if (req.syndicateCard == null) {
          _fail('يُرجى رفع بطاقة النقابة');
          return;
        }

        cardUrl = await _uploadCard(req.syndicateCard!);
      }

      final user = UserModel(
        uid: created.uid,
        name: req.name.trim(),
        email: created.email ?? req.email.trim(),
        age: req.age,
        gender: req.gender,
        role: req.role,
        isApproved: req.role != UserRole.doctor,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        specialty: req.specialty,
        degree: req.degree,
        licenseNumber: req.licenseNumber,
        yearsOfExperience: req.yearsOfExperience,
        syndicateCardUrl: cardUrl,
      );

      // نفس الكتابة الذرّية اللي في register(): الملف الشخصي + حجز الإيميل
      // (+ ربط المساعد بالطبيب ومسح الدعوة) في batch واحد.
      final batch = _db.batch();
      batch.set(_db.collection('users').doc(created.uid), user.toMap());
      batch.set(_session.emailReservationRef(user.email), {'uid': created.uid});
      if (req.role == UserRole.assistant && invite != null) {
        _addAssistantLink(batch, created.uid, user, invite);
      }
      try {
        await batch.commit();
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          _fail(_socialFailureMessage(req.role == UserRole.assistant
              ? 'تعذر ربط حسابك بالدعوة، أو البريد الإلكتروني مستخدم بحساب آخر'
              : 'هذا البريد الإلكتروني مستخدم بحساب آخر'));
          return;
        }
        rethrow;
      }

      _profileCommitted = true;

      // الطبيب ينتظر الموافقة
      if (!user.isApproved) {
        if (!await _endAuthSession('لا يزال حسابك قيد المراجعة من الإدارة.')) {
          return;
        }

        emit( RegisterPendingApproval());
        return;
      }

      await _session.saveSession(user);

      emit(RegisterSuccess(user));
      return;
    } on FirebaseAuthException catch (e) {
      debugPrint('registerWithGoogle FirebaseAuthException: ${e.code}');
      _fail(_socialFailureMessage(authMessage(e.code)));
    } catch (e) {
      debugPrint('registerWithGoogle error: $e');
      _fail(_socialFailureMessage(
        'حدث خطأ أثناء إكمال التسجيل، يُرجى المحاولة مرة أخرى',
      ));
    }
  }

  /// بعد التسجيل الاجتماعي: لو الملف الشخصي اتكتب فعلاً مينفعش نقول للمستخدمة
  /// تعيد التسجيل، لأن إعادة المحاولة هتلاقي الحساب موجود.
  String _socialFailureMessage(String base) => _profileCommitted
      ? 'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس طريقة الدخول.'
      : base;

  /// بيحوّل نتيجة الأداة المشتركة لـ RegisterFailure ويرجع false لو لازم الدالة تقف.
  Future<bool> _endAuthSession(String resultMessage) async {
    final error = await _session.endAuthSession(resultMessage);

    if (error == null) return true;

    _fail(error);
    return false;
  }

  /// يمسح حساب Auth لو ملوش مستند في users، وبعدها يخرج.
  Future<void> _deleteIncompleteAccount(User u) async {
    try {
      final exists = (await _db
          .collection('users')
          .doc(u.uid)
          .get(const GetOptions(source: Source.server)))
          .exists;

      if (!exists) await u.delete();
    } catch (e) {
      debugPrint('_deleteIncompleteAccount: $e');
    }

    // منطلعش من جلسة أحدث: لو المستخدم الحالي بقى حساب تاني بعد الانتظار
    // اللي فوق، يبقى مش بتاعنا نخرّجه.
    final current = _auth.currentUser;
    if (current == null || current.uid == u.uid) {
      await _session.clearGoogleSession();
    }
  }

  /// مسح الحساب لو التسجيل فشل في النص.
  /// بترجع true لو مفيش حساب ناقص فاضل (اتمسح أو مكانش موجود)،
  /// وfalse لو المسح فشل.
  Future<bool> _rollback(User? u) async {
    if (u == null) return true;

    try {
      await u.delete();
      return true;
    } catch (e) {
      debugPrint('_rollback: $e');
      return false;
    }
  }

  /// رسالة الفشل بعد تسجيل بالإيميل، حسب حالة الحساب:
  /// - المستند اتحفظ: الحساب اتعمل، مفيش مسح، والمستخدمة تجرّب تسجيل الدخول.
  /// - المستند ماتحفظش: بنمسح حساب Auth الناقص، ولو المسح فشل بنقولها.
  Future<String> _failedRegistrationMessage(
      User? created,
      bool profileSaved,
      String baseMessage,
      ) async {
    if (profileSaved) {
      return 'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس البريد الإلكتروني.';
    }

    final cleaned = await _rollback(created);

    if (cleaned) return baseMessage;

    return '$baseMessage\nتعذر إلغاء التسجيل الناقص تلقائيًا. تواصل مع فريق التطبيق لمراجعة الحساب.';
  }

  // ---------------- رفع كارنيه النقابة ----------------

  Future<String> _uploadCard(File file) async {
    final form = FormData.fromMap({
      'upload_preset': _uploadPreset,
      'file': await MultipartFile.fromFile(file.path),
    });

    final res = await _dio.post(
      'https://api.cloudinary.com/v1_1/$_cloudName/auto/upload',
      data: form,
      options: Options(
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    return res.data['secure_url'] as String;
  }

  // ---------------- دعوات المساعدين ----------------

  static const _noInviteMsg =
      'الإيميل ده مش مدعو من دكتور. اطلب من الدكتور يبعتلك دعوة على نفس الإيميل الأول.';

  // الدعوة مفتاحها الإيميل بحروف صغيرة: assistant_invites/{email}
  Future<Map<String, dynamic>?> _readInvite(String email) async {
    try {
      final snap = await _db
          .collection('assistant_invites')
          .doc(email.trim().toLowerCase())
          .get();
      return snap.exists ? snap.data() : null;
    } on FirebaseException catch (e) {
      debugPrint('invite read failed: ${e.code}');
      return null;
    }
  }

  // ربط المساعد بالطبيب ومسح الدعوة داخل نفس الـ batch
  void _addAssistantLink(
      WriteBatch batch,
      String uid,
      UserModel user,
      Map<String, dynamic> invite,
      ) {
    batch.set(_db.collection('assistants').doc(uid), {
      'doctorId': invite['doctorId'],
      'doctorName': invite['doctorName'] ?? '',
      'username': user.name,
      'email': user.email.trim().toLowerCase(),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    batch.delete(_db
        .collection('assistant_invites')
        .doc(user.email.trim().toLowerCase()));
  }
}
