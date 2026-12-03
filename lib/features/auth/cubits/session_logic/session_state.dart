import 'package:equatable/equatable.dart';

/// عدّاد بيخلّي كل state "إشعار" مختلف عن اللي قبله،
/// فنفس الرسالة لو اتكررت تظهر تاني (بديل messageId في قالب الفريق).
int _eventCounter = 0;

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionInitial extends SessionState {
  const SessionInitial();
}

class SessionFailure extends SessionState {
  SessionFailure(this.message) : id = ++_eventCounter;

  final String message;
  final int id;

  @override
  List<Object?> get props => [message, id];
}
