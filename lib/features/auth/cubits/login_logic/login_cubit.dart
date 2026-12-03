import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../../models/login_request.dart';
import '../../models/user_model.dart';
import '../auth_messages.dart';
import '../auth_session_helper.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    AuthSessionHelper? session,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _session = session ?? AuthSessionHelper(auth: auth, db: db),
        super(const LoginInitial());

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final AuthSessionHelper _session;

  // لازم يكون مش const عشان نفس الرسالة مرتين ورا بعض تتعرض تاني
  void _fail(String message) => emit(LoginFailure(message));

  // ---------------- تسجيل الدخول العادي ----------------

  Future<void> login(LoginRequest req) async {
    emit(const LoginLoading());

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: req.email.trim(),
        password: req.password,
      );

      final firebaseUser = cred.user;

      if (firebaseUser == null) {
        _fail('تعذر تسجيل الدخول');
        return;
      }

      // قراءة من السيرفر صراحة: غياب المستند لازم يتأكد من السيرفر مش من الكاش
      final snap = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get(const GetOptions(source: Source.server));

      if (!snap.exists) {
        await _auth.signOut();

        _fail(
          'تسجيل هذا الحساب لم يكتمل. تواصل مع فريق التطبيق لمراجعة الحساب.',
        );
        return;
      }

      final user = UserModel.fromMap(snap.data()!);

      if (!user.isApproved) {
        await _auth.signOut();

        final rejected = rejectionMessage(snap.data()!);
        if (rejected != null) {
          _fail(rejected);
          return;
        }

        emit( LoginPendingApproval());
        return;
      }

      await _session.saveSession(user, remember: req.remember);

      emit(LoginSuccess(user));
    } on FirebaseAuthException catch (e) {
      debugPrint('login FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code));
    } catch (e) {
      debugPrint('login error: $e');
      _fail('حدث خطأ، يُرجى المحاولة مرة أخرى');
    }
  }

  // ---------------- تسجيل الدخول باستخدام Google ----------------

  Future<void> loginWithGoogle({bool remember = true}) async {
    emit(const LoginLoading());

    try {
      final googleUser = await _session.googleSignIn.signIn();

      if (googleUser == null) {
        emit(const LoginInitial());
        return;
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

      if (!snap.exists) {
        // حساب Auth بدون ملف شخصي (القراءة من السيرفر): منمسحوش تلقائيًا.
        // بنخرّج الجلسة بس، وتقدر تكمّل بإنشاء حساب بنفس مزوّد الدخول
        // (startXRegistration بيرجع لنفس الحساب ويكمّل الملف الشخصي).
        if (!await _endAuthSession(
            'لا يوجد حساب مسجل بهذا البريد. يُرجى إنشاء حساب جديد أولاً')) {
          return;
        }

        _fail('لا يوجد حساب مسجل بهذا البريد. يُرجى إنشاء حساب جديد أولاً');
        return;
      }

      final user = UserModel.fromMap(snap.data()!);

      if (!user.isApproved) {
        final rejected = rejectionMessage(snap.data()!);

        if (!await _endAuthSession(
            rejected ?? 'لا يزال حسابك قيد المراجعة من الإدارة.')) {
          return;
        }

        if (rejected != null) {
          _fail(rejected);
          return;
        }

        emit( LoginPendingApproval());
        return;
      }

      await _session.saveSession(user, remember: remember);

      emit(LoginSuccess(user));
    } on FirebaseAuthException catch (e) {
      debugPrint('loginWithGoogle FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code));
    } catch (e) {
      debugPrint('loginWithGoogle error: $e');
      _fail('حدث خطأ أثناء تسجيل الدخول بجوجل، حاول مرة أخرى');
    }
  }

  // ---------------- تسجيل الدخول باستخدام Facebook ----------------

  /// تسجيل فيسبوك في Firebase. بترجع null لو المستخدم لغى أو حصل خطأ
  /// (والحالة اتبعتت بالفعل).
  Future<User?> _signInWithFacebook(String tag) async {
    final result = await FacebookAuth.instance.login(
      permissions: ['public_profile', 'email'],
    );

    if (result.status == LoginStatus.cancelled) {
      emit(const LoginInitial());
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

  Future<void> loginWithFacebook({bool remember = true}) async {
    emit(const LoginLoading());

    try {
      final firebaseUser = await _signInWithFacebook('loginWithFacebook');

      if (firebaseUser == null) return;

      final snap = await _db
          .collection('users')
          .doc(firebaseUser.uid)
          .get(const GetOptions(source: Source.server));

      if (!snap.exists) {
        // حساب Auth بدون ملف شخصي (القراءة من السيرفر): منمسحوش تلقائيًا.
        // بنخرّج الجلسة بس، وتقدر تكمّل بإنشاء حساب بنفس مزوّد الدخول
        // (startXRegistration بيرجع لنفس الحساب ويكمّل الملف الشخصي).
        if (!await _endAuthSession(
            'لا يوجد حساب مسجل بهذا الحساب. يُرجى إنشاء حساب جديد أولاً')) {
          return;
        }

        _fail('لا يوجد حساب مسجل بهذا الحساب. يُرجى إنشاء حساب جديد أولاً');
        return;
      }

      final user = UserModel.fromMap(snap.data()!);

      if (!user.isApproved) {
        final rejected = rejectionMessage(snap.data()!);

        if (!await _endAuthSession(
            rejected ?? 'لا يزال حسابك قيد المراجعة من الإدارة.')) {
          return;
        }

        if (rejected != null) {
          _fail(rejected);
          return;
        }

        emit( LoginPendingApproval());
        return;
      }

      await _session.saveSession(user, remember: remember);

      emit(LoginSuccess(user));
    } on FirebaseAuthException catch (e) {
      debugPrint('loginWithFacebook FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code));
    } catch (e) {
      debugPrint('loginWithFacebook error: $e');
      _fail('حدث خطأ أثناء تسجيل الدخول بفيسبوك، حاول مرة أخرى');
    }
  }

  /// بيحوّل نتيجة الأداة المشتركة لـ AuthFailure ويرجع false لو لازم الدالة تقف.
  Future<bool> _endAuthSession(String resultMessage) async {
    final error = await _session.endAuthSession(resultMessage);

    if (error == null) return true;

    _fail(error);
    return false;
  }
}
