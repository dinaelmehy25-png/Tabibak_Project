import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/doctor_request.dart';
import 'admin_state.dart';
import '../../../core/localization/locale_cubit.dart';

/// Admin screens logic. Security does NOT live here: the admin check below is
/// only for the screens. The real protection is in Firestore Rules
/// (admins/{uid} registry, doctor-only read, 3 writable fields).
class AdminCubit extends Cubit<AdminState> {
  AdminCubit({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance,
        super(const AdminState());

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Every sign-in/sign-out/account change bumps this number. Any async work
  /// that started under an older number is dropped, so a slow answer can never
  /// show data (or admin access) to a session that no longer exists.
  int _epoch = 0;
  String? _adminUid;
  StreamSubscription<User?>? _authSub;

  bool _stale(int e) => isClosed || e != _epoch;

  @override
  Future<void> close() async {
    _epoch++;
    await _authSub?.cancel();
    return super.close();
  }

  /// Fail closed: if the signed-in account disappears or changes while the
  /// admin screens are open, wipe the data right away.
  void _watchAuth() {
    _authSub?.cancel();
    _authSub = _auth.authStateChanges().listen((user) {
      if (isClosed || state.session != AdminSession.admin) return;
      if (user != null && user.uid == _adminUid) return;
      _epoch++;
      _adminUid = null;
      if (user == null) {
        emit(const AdminState(session: AdminSession.signedOut));
      } else {
        emit(const AdminState(session: AdminSession.checking));
        _confirmAdmin(user, _epoch);
      }
    }, onError: (_) {
      if (isClosed) return;
      _epoch++;
      _adminUid = null;
      emit(const AdminState(session: AdminSession.signedOut));
    });
  }

  static String get _notAdminMsg => LocaleCubit.strings.thisAccountIsNotAuthorized;

  /// Restores a saved sign-in (web keeps it) and confirms it is an admin.
  Future<void> start() async {
    final e = ++_epoch;
    User? user;
    try {
      user = await _auth.authStateChanges().first;
    } catch (_) {
      user = null;
    }
    if (_stale(e)) return;
    if (user == null) {
      emit(state.copyWith(session: AdminSession.signedOut));
      return;
    }
    await _confirmAdmin(user, e);
  }

  Future<void> login(String email, String password) async {
    final mail = email.trim();
    if (mail.isEmpty || password.isEmpty || state.isLoggingIn) return;
    final e = ++_epoch;
    _adminUid = null;
    emit(AdminState(session: state.session, isLoggingIn: true));
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: mail, password: password);
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'no-user');
      if (_stale(e)) {
        // logout/close happened while signing in: do not stay signed in.
        try {
          await _auth.signOut();
        } catch (_) {}
        return;
      }
      await _confirmAdmin(user, e);
    } on FirebaseAuthException catch (err) {
      if (_stale(e)) return;
      emit(state.copyWith(
          isLoggingIn: false,
          message: _loginMessage(err.code),
          isError: true));
    } catch (_) {
      if (_stale(e)) return;
      emit(state.copyWith(
          isLoggingIn: false,
          message: LocaleCubit.strings.couldNotSignInPlease,
          isError: true));
    }
  }

  String _loginMessage(String code) {
    switch (code) {
      case 'network-request-failed':
        return LocaleCubit.strings.checkYourInternetConnectionAnd;
      case 'too-many-requests':
        return LocaleCubit.strings.tooManyAttemptsWaitA;
      case 'invalid-email':
        return LocaleCubit.strings.enterAValidEmailAddress;
      default:
      // wrong password and unknown account get the same text on purpose.
        return LocaleCubit.strings.theEmailOrPasswordIs;
    }
  }

  Future<void> _confirmAdmin(User user, int e) async {
    try {
      final snap = await _db.collection('admins').doc(user.uid).get(const GetOptions(source: Source.server));
      if (_stale(e)) return;
      if (!snap.exists) {
        emit(const AdminState(session: AdminSession.signedOut));
        await _auth.signOut();
        if (_stale(e)) return;
        emit(state.copyWith(
            session: AdminSession.signedOut,
            isLoggingIn: false,
            message: _notAdminMsg,
            isError: true));
        return;
      }
      _adminUid = user.uid;
      emit(state.copyWith(session: AdminSession.admin, isLoggingIn: false));
      _watchAuth();
      await load();
    } catch (_) {
      if (_stale(e)) return;
      _adminUid = null;
      emit(const AdminState(session: AdminSession.signedOut));
      try {
        await _auth.signOut();
      } catch (_) {}
      if (_stale(e)) return;
      emit(state.copyWith(
          session: AdminSession.signedOut,
          isLoggingIn: false,
          message: LocaleCubit.strings.couldNotVerifyAdminPermission,
          isError: true));
    }
  }

  /// Screens are cleared FIRST, then sign-out is attempted. A failed sign-out
  /// can never leave the doctor list on screen.
  Future<void> logout() async {
    _epoch++;
    _adminUid = null;
    if (isClosed) return;
    emit(const AdminState(session: AdminSession.signedOut));
    try {
      await _auth.signOut();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
          signOutFailed: true,
          message: LocaleCubit.strings.signOutDidNotComplete,
          isError: true));
    }
  }

  Future<void> load() async {
    if (state.session != AdminSession.admin) return;
    final e = _epoch;
    emit(state.copyWith(isLoading: true, loadFailed: false));
    try {
      final snap = await _db
          .collection('users')
          .where('role', isEqualTo: 'doctor')
          .get(const GetOptions(source: Source.server));
      final list = <DoctorRequest>[];
      for (final d in snap.docs) {
        final r = _fromDoc(d.id, d.data());
        if (r != null) list.add(r);
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (_stale(e)) return;
      emit(state.copyWith(requests: list, isLoading: false));
    } catch (_) {
      if (_stale(e)) return;
      // old rows are dropped: after a failed refresh nothing old looks current.
      emit(state.copyWith(
          requests: const [],
          isLoading: false,
          loadFailed: true,
          message: LocaleCubit.strings.couldNotLoadTheRequests2,
          isError: true));
    }
  }

  /// int, num or Firestore Timestamp -> int (ms for Timestamp); else null.
  static int? _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is Timestamp) return v.millisecondsSinceEpoch;
    return null;
  }

  /// users/{uid} (role doctor) -> screen model. Legacy docs without
  /// reviewStatus: isApproved true = approved, otherwise pending.
  DoctorRequest? _fromDoc(String id, Map<String, dynamic> m) {
    final name = m['name'];
    final email = m['email'];
    if (name is! String || email is! String) return null;
    // suspended is checked before isApproved so a half-written doc never
    // shows as accepted.
    final status = m['reviewStatus'] == 'suspended'
        ? DoctorRequestStatus.suspended
        : m['reviewStatus'] == 'rejected'
        ? DoctorRequestStatus.rejected
        : (m['isApproved'] == true
        ? DoctorRequestStatus.approved
        : DoctorRequestStatus.pending);
    String? str(String k) => m[k] is String ? m[k] as String : null;
    return DoctorRequest(
      uid: id,
      name: name,
      email: email,
      createdAt: _asInt(m['createdAt']) ?? 0,
      status: status,
      specialty: str('specialty'),
      degree: str('degree'),
      licenseNumber: str('licenseNumber'),
      yearsOfExperience: _asInt(m['yearsOfExperience']),
      syndicateCardUrl: str('syndicateCardUrl'),
      rejectionReason: (status == DoctorRequestStatus.rejected ||
          status == DoctorRequestStatus.suspended)
          ? str('rejectionReason')
          : null,
    );
  }

  /// Returns true when the decision was saved.
  Future<bool> approve(String uid, {String? doneMessage}) async {
    if (state.session != AdminSession.admin ||
        state.busyUid != null ||
        state.find(uid) == null) {
      return false;
    }
    final e = _epoch;
    emit(state.copyWith(busyUid: uid));
    try {
      await _db.collection('users').doc(uid).update({
        'isApproved': true,
        'reviewStatus': 'approved',
        'rejectionReason': FieldValue.delete(),
      });
      if (_stale(e)) return true;
      _applyLocal(
          uid,
              (d) => d.copyWith(
              status: DoctorRequestStatus.approved,
              clearRejectionReason: true));
      emit(state.copyWith(
          clearBusy: true,
          message: doneMessage ?? LocaleCubit.strings.theDoctorWasApproved));
      return true;
    } catch (_) {
      if (_stale(e)) return false;
      emit(state.copyWith(
          clearBusy: true,
          message: LocaleCubit.strings.approvalFailedPleaseTryAgain,
          isError: true));
      return false;
    }
  }

  /// A reason is required: the doctor needs to know what to fix.
  /// The record is kept (reviewStatus rejected), never deleted.
  Future<bool> reject(String uid, String reason) async {
    final clean = reason.trim();
    if (state.session != AdminSession.admin ||
        clean.isEmpty ||
        clean.length > 300 ||
        state.busyUid != null ||
        state.find(uid) == null) {
      if (clean.length > 300) {
        emit(state.copyWith(
            message: LocaleCubit.strings.theRejectionReasonMustBe, isError: true));
      }
      return false;
    }
    final e = _epoch;
    emit(state.copyWith(busyUid: uid));
    try {
      await _db.collection('users').doc(uid).update({
        'isApproved': false,
        'reviewStatus': 'rejected',
        'rejectionReason': clean,
      });
      if (_stale(e)) return true;
      _applyLocal(
          uid,
              (d) => d.copyWith(
              status: DoctorRequestStatus.rejected, rejectionReason: clean));
      emit(
          state.copyWith(clearBusy: true, message: LocaleCubit.strings.theRequestWasRejectedAnd));
      return true;
    } catch (_) {
      if (_stale(e)) return false;
      emit(state.copyWith(
          clearBusy: true,
          message: LocaleCubit.strings.rejectionFailedPleaseTryAgain,
          isError: true));
      return false;
    }
  }

  /// Stops an ACCEPTED doctor. The account is not deleted: the doctor keeps
  /// their data and can be reactivated. A reason is required (the doctor sees
  /// it at login). Only works from the accepted state. Same session/epoch
  /// guards as approve and reject.
  Future<bool> suspend(String uid, String reason) async {
    final clean = reason.trim();
    if (state.session != AdminSession.admin ||
        state.find(uid)?.status != DoctorRequestStatus.approved ||
        clean.isEmpty ||
        clean.length > 300 ||
        state.busyUid != null) {
      if (clean.length > 300) {
        emit(state.copyWith(
            message: LocaleCubit.strings.theSuspensionReasonMustBe, isError: true));
      }
      return false;
    }
    final e = _epoch;
    emit(state.copyWith(busyUid: uid));
    try {
      await _db.collection('users').doc(uid).update({
        'isApproved': false,
        'reviewStatus': 'suspended',
        'rejectionReason': clean,
      });
      if (_stale(e)) return true;
      _applyLocal(
          uid,
              (d) => d.copyWith(
              status: DoctorRequestStatus.suspended, rejectionReason: clean));
      emit(state.copyWith(clearBusy: true, message: LocaleCubit.strings.theDoctorAccountWasSuspended));
      return true;
    } catch (_) {
      if (_stale(e)) return false;
      emit(state.copyWith(
          clearBusy: true,
          message: LocaleCubit.strings.suspensionFailedPleaseTryAgain,
          isError: true));
      return false;
    }
  }

  /// Lifts a suspension: same write as an approval, only from suspended.
  Future<bool> reactivate(String uid) async {
    if (state.find(uid)?.status != DoctorRequestStatus.suspended) return false;
    return approve(uid, doneMessage: LocaleCubit.strings.theDoctorWasReactivated);
  }

  void setQuery(String q) {
    if (state.session != AdminSession.admin) return;
    emit(state.copyWith(query: q));
  }

  void setSpecialty(String? s) {
    if (state.session != AdminSession.admin) return;
    emit(s == null
        ? state.copyWith(clearSpecialty: true)
        : state.copyWith(specialty: s));
  }

  void clearFilters() {
    if (state.session != AdminSession.admin) return;
    emit(state.copyWith(query: '', clearSpecialty: true));
  }

  void _applyLocal(String uid, DoctorRequest Function(DoctorRequest) f) {
    if (isClosed) return;
    emit(state.copyWith(requests: [
      for (final d in state.requests) d.uid == uid ? f(d) : d,
    ]));
  }
}
