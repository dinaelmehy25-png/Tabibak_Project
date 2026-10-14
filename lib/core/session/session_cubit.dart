import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/prefs.dart';
import '../storage/secure_storage.dart';
import 'user_role.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

class SessionState extends Equatable {
  const SessionState({this.status = SessionStatus.unknown, this.role});
  final SessionStatus status;
  final UserRole? role;

  @override
  List<Object?> get props => [status, role];
}

/// App-wide session: who is signed in and with which role.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({required TokenStorage tokens, required AppPrefs prefs})
      : _tokens = tokens,
        _prefs = prefs,
        super(const SessionState());

  final TokenStorage _tokens;
  final AppPrefs _prefs;

  Future<void> restore() async {
    final results = await Future.wait([
      _tokens.accessToken,
      Future<void>.delayed(const Duration(milliseconds: 1200)), // splash
    ]);
    final token = results.first as String?;
    final role = UserRole.parse(_prefs.role);
    if (token != null && token.isNotEmpty && role != null) {
      emit(SessionState(status: SessionStatus.authenticated, role: role));
    } else {
      emit(const SessionState(status: SessionStatus.unauthenticated));
    }
  }

  Future<void> signedIn({
    required UserRole role,
    required String accessToken,
    String? refreshToken,
  }) async {
    await _tokens.save(access: accessToken, refresh: refreshToken);
    await _prefs.setRole(role.name);
    emit(SessionState(status: SessionStatus.authenticated, role: role));
  }

  Future<void> signOut() async {
    await _tokens.clear();
    await _prefs.setRole(null);
    emit(const SessionState(status: SessionStatus.unauthenticated));
  }
}
