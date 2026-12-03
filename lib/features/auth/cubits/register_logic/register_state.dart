import 'package:equatable/equatable.dart';

import '../../models/user_model.dart';

/// عدّاد بيخلّي كل state "إشعار" مختلف عن اللي قبله،
/// فنفس الرسالة لو اتكررت تظهر تاني (بديل messageId في قالب الفريق).
int _eventCounter = 0;

sealed class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object?> get props => [];
}

class RegisterInitial extends RegisterState {
  const RegisterInitial();
}

class RegisterLoading extends RegisterState {
  const RegisterLoading();
}

class RegisterSuccess extends RegisterState {
  const RegisterSuccess(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

/// دكتور سجّل أو حاول يدخل وحسابه لسه متراجعش
class RegisterPendingApproval extends RegisterState {
  RegisterPendingApproval() : id = ++_eventCounter;

  final int id;

  @override
  List<Object?> get props => [id];
}

class RegisterFailure extends RegisterState {
  RegisterFailure(this.message) : id = ++_eventCounter;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}
