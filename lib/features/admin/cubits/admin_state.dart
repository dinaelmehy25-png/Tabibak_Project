import '../models/doctor_request.dart';

/// Where the admin is in the sign-in flow.
/// checking: restoring a saved session; signedOut: show login;
/// admin: signed in and confirmed in the admins registry.
enum AdminSession { checking, signedOut, admin }

/// One state object, same idea as AuthState: [messageId] changes on every new
/// message so the same text can be shown twice.
class AdminState {
  const AdminState({
    this.session = AdminSession.checking,
    this.isLoggingIn = false,
    this.requests = const [],
    this.isLoading = false,
    this.loadFailed = false,
    this.signOutFailed = false,
    this.busyUid,
    this.query = '',
    this.specialty,
    this.message,
    this.messageId = 0,
    this.isError = false,
  });

  final AdminSession session;
  final bool isLoggingIn;
  final List<DoctorRequest> requests;
  final bool isLoading;
  final bool loadFailed;

  /// Sign-out did not finish: the account may still be signed in on this
  /// browser. The login screen then offers a retry.
  final bool signOutFailed;

  /// uid of the request being approved/rejected right now.
  final String? busyUid;

  /// Search text (name, email, specialty, license number) and specialty filter.
  final String query;
  final String? specialty;
  final String? message;
  final int messageId;
  final bool isError;

  List<DoctorRequest> byStatus(DoctorRequestStatus s) =>
      requests.where((d) => d.status == s).toList();

  bool get hasFilter => query.trim().isNotEmpty || specialty != null;

  /// Same as [byStatus] but with the search text and specialty filter applied.
  List<DoctorRequest> visible(DoctorRequestStatus s) {
    final q = query.trim().toLowerCase();
    return requests.where((d) {
      if (d.status != s) return false;
      if (specialty != null && d.specialty != specialty) return false;
      if (q.isEmpty) return true;
      return [d.name, d.email, d.specialty, d.licenseNumber]
          .any((v) => (v ?? '').toLowerCase().contains(q));
    }).toList();
  }

  /// The specialties offered at doctor sign-up (same list and spelling as
  /// register_screen.dart _specialties). Keep both lists in sync.
  static const signupSpecialties = [
    'Cardiology',
    'Internal Medicine',
    'Orthopedics',
    'Pediatrics',
    'Dentistry',
    'Ophthalmology',
    'Neurology',
    'Obstetrics & Gynecology',
    'Dermatology',
  ];

  /// Filter menu: the full sign-up list, then any other specialty found on
  /// loaded doctors (old or edited data), so no doctor becomes unfilterable.
  List<String> get specialties {
    final extra = <String>{
      for (final d in requests)
        if ((d.specialty ?? '').trim().isNotEmpty) d.specialty!.trim(),
    }..removeAll(signupSpecialties);
    return [...signupSpecialties, ...(extra.toList()..sort())];
  }

  DoctorRequest? find(String uid) {
    for (final d in requests) {
      if (d.uid == uid) return d;
    }
    return null;
  }

  AdminState copyWith({
    AdminSession? session,
    bool? isLoggingIn,
    List<DoctorRequest>? requests,
    bool? isLoading,
    bool? loadFailed,
    bool? signOutFailed,
    String? busyUid,
    bool clearBusy = false,
    String? query,
    String? specialty,
    bool clearSpecialty = false,
    String? message,
    bool? isError,
  }) =>
      AdminState(
        session: session ?? this.session,
        isLoggingIn: isLoggingIn ?? this.isLoggingIn,
        requests: requests ?? this.requests,
        isLoading: isLoading ?? this.isLoading,
        loadFailed: loadFailed ?? this.loadFailed,
        signOutFailed: signOutFailed ?? this.signOutFailed,
        busyUid: clearBusy ? null : (busyUid ?? this.busyUid),
        query: query ?? this.query,
        specialty: clearSpecialty ? null : (specialty ?? this.specialty),
        message: message,
        messageId: message == null ? messageId : messageId + 1,
        isError: message == null ? false : (isError ?? false),
      );
}
