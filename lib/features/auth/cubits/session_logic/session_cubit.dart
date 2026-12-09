import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/clinic_sync_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../auth_session_helper.dart';
import 'session_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    FirebaseAuth? auth,
    AuthSessionHelper? session,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _session = session ?? AuthSessionHelper(auth: auth),
        super(const SessionInitial());

  final FirebaseAuth _auth;
  final AuthSessionHelper _session;

  // لازم يكون مش const عشان نفس الرسالة مرتين ورا بعض تتعرض تاني
  void _fail(String message) => emit(SessionFailure(message));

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
}
