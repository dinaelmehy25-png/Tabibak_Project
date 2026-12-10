import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../auth_messages.dart';
import '../auth_session_helper.dart';
import 'session_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    FirebaseAuth? auth,
    AuthSessionHelper? session,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _session = session ?? AuthSessionHelper(auth: auth),
        super(const SessionInitial()) {
    _watchAccount();
  }

  final FirebaseAuth _auth;
  final AuthSessionHelper _session;

  // مراقبة الحساب طول ما فيه حد مسجل (بيتفتح مع الدخول وبيتقفل مع الخروج).
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  bool _kicked = false;

  // لازم يكون مش const عشان نفس الرسالة مرتين ورا بعض تتعرض تاني
  void _fail(String message) => emit(SessionFailure(message));

  /// السبلاش بيتحقق من الحساب مرة واحدة وقت الفتح. بعد كده مفيش حاجة بتراقبه،
  /// فلو الأدمن أوقف الدكتور وهو جوّه التطبيق بيفضل شغال لحد ما يقفل ويفتح.
  /// الاشتراك ده بيقفل الجلسة في نفس اللحظة اللي الوقف بيوصل فيها.
  void _watchAccount() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    _userSub?.cancel();
    _userSub = null;
    _kicked = false;
    if (user == null) return;

    // أول إشعار هو الوضع الحالي وقت الفتح — السبلاش هو اللي بيحكم عليه.
    // الاشتراك ده للتغيير اللي بيحصل بعد كده، مش لتقييم جلسة لسه بتتفتح.
    var first = true;
    _userSub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snap) {
      if (first) {
        first = false;
        return;
      }
      final data = snap.data();
      if (data == null) return;
      final message = rejectionMessage(data);
      if (message == null || _kicked) return;
      _kicked = true;
      unawaited(_kick(message));
    }, onError: (Object e) => debugPrint('session watch: $e'));
  }

  /// بيقفل الجلسة وبيبلّغ الشاشة إن السبب وقف من الأدمن مش خروج من المستخدم.
  Future<void> _kick(String message) async {
    await _userSub?.cancel();
    _userSub = null;
    await logout();
    if (isClosed) return;
    emit(SessionSuspended(message));
  }

  /// بترجع true لو الجلسة اتقفلت فعلاً ومسح البيانات المحلية نجح.
  /// فشل Google/Facebook (جلسات المزوّد) بيتسجّل بس ومبيمنعش باقي الخطوات.
  /// فشل Firebase signOut أو مسح Hive فشل حقيقي: بنبعت SessionFailure ومبنقولش
  /// "خرجنا" (مفيش SessionInitial) لأن ده كان هيبقى كدب.
  ///
  /// ضغطتين ورا بعض بيشاركوا نفس العملية (مفيش خروج مرتين ولا حالتين متداخلتين).
  Future<bool> logout() =>
      _logoutInFlight ??= _logoutOnce().whenComplete(() => _logoutInFlight = null);

  Future<bool>? _logoutInFlight;

  Future<bool> _logoutOnce() async {
    var sessionEnded = true;
    var localWiped = true;

    try {
      await _auth.signOut();
    } catch (e) {
      sessionEnded = false;
      debugPrint('logout auth.signOut: $e');
    }

    await _session.signOutProviders();

    // نرجّع الـ listeners للمفاتيح العامة ('me') بعد الخروج.
    unawaited(ClinicSyncService.restart());

    try {
      await HiveService.logout();
    } catch (e) {
      localWiped = false;
      debugPrint('logout HiveService.logout: $e');
    }

    if (!sessionEnded) {
      _fail(LocaleCubit.strings.errLogoutFailed);
      return false;
    }

    if (!localWiped) {
      _fail(LocaleCubit.strings.errLogoutLocalWipeFailed);
      return false;
    }

    emit(const SessionInitial());
    return true;
  }

  @override
  Future<void> close() async {
    await _userSub?.cancel();
    await _authSub?.cancel();
    return super.close();
  }
}
