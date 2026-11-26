import 'package:equatable/equatable.dart';

import '../models/user_model.dart';

/// عدّاد بيخلّي كل state "إشعار" مختلف عن اللي قبله،
/// فنفس الرسالة لو اتكررت تظهر تاني (بديل messageId في قالب الفريق).
int _eventCounter = 0;

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

/// دكتور سجّل أو حاول يدخل وحسابه لسه متراجعش
class AuthPendingApproval extends AuthState {
  AuthPendingApproval() : id = ++_eventCounter;

  final int id;

  @override
  List<Object?> get props => [id];
}

class AuthResetEmailSent extends AuthState {
  AuthResetEmailSent(this.email) : id = ++_eventCounter;

  final String email;
  final int id;

  @override
  List<Object?> get props => [email, id];
}

class AuthFailure extends AuthState {
  AuthFailure(this.message) : id = ++_eventCounter;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}