import 'package:equatable/equatable.dart';

/// عدّاد بيخلّي كل state "إشعار" مختلف عن اللي قبله،
/// فنفس الرسالة لو اتكررت تظهر تاني (بديل messageId في قالب الفريق).
int _eventCounter = 0;

sealed class PasswordState extends Equatable {
  const PasswordState();

  @override
  List<Object?> get props => [];
}

class PasswordInitial extends PasswordState {
  const PasswordInitial();
}

class PasswordLoading extends PasswordState {
  const PasswordLoading();
}

class PasswordResetEmailSent extends PasswordState {
  PasswordResetEmailSent(this.email) : id = ++_eventCounter;

  final String email;
  final int id;

  @override
  List<Object?> get props => [email, id];
}

class PasswordFailure extends PasswordState {
  PasswordFailure(this.message) : id = ++_eventCounter;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}
