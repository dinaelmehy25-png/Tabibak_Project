import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth_messages.dart';
import 'password_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class PasswordCubit extends Cubit<PasswordState> {
  PasswordCubit({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance,
        super(const PasswordInitial());

  final FirebaseAuth _auth;

  // لازم يكون مش const عشان نفس الرسالة مرتين ورا بعض تتعرض تاني
  void _fail(String message) => emit(PasswordFailure(message));

  // ---------------- استعادة كلمة المرور ----------------

  Future<void> forgotPassword(String email) async {
    emit(const PasswordLoading());

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());

      emit(PasswordResetEmailSent(email));
    } on FirebaseAuthException catch (e) {
      debugPrint('forgotPassword FirebaseAuthException: ${e.code}');
      _fail(authMessage(e.code, forgot: true));
    } catch (e) {
      debugPrint('forgotPassword error: $e');
      _fail(LocaleCubit.strings.errGeneric);
    }
  }
}
