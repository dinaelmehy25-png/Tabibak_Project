import 'package:equatable/equatable.dart';

import '../../models/user_model.dart';

/// عدّاد بيخلّي كل state "إشعار" مختلف عن اللي قبله،
/// فنفس الرسالة لو اتكررت تظهر تاني (بديل messageId في قالب الفريق).
int _eventCounter = 0;

sealed class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

class LoginInitial extends LoginState {
  const LoginInitial();
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  const LoginSuccess(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

/// دكتور سجّل أو حاول يدخل وحسابه لسه متراجعش
class LoginPendingApproval extends LoginState {
  LoginPendingApproval() : id = ++_eventCounter;

  final int id;

  @override
  List<Object?> get props => [id];
}

class LoginFailure extends LoginState {
  LoginFailure(this.message) : id = ++_eventCounter;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}
