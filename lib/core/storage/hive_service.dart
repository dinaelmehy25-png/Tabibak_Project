import 'package:hive_flutter/hive_flutter.dart';

import '../constants/user_role.dart';

/// Local database (Hive). Call [init] once in main() before runApp.
///
/// Models are stored as plain Maps (`toMap()` / `fromMap()`).
class HiveService {
  HiveService._();

  // Box names
  static const session = 'session';
  static const users = 'users';
  static const doctors = 'doctors';
  static const appointments = 'appointments';
  static const prescriptions = 'prescriptions';
  static const notifications = 'notifications';
  static const medicalRecords = 'medical_records';

  // Doctor feature boxes
  static const consultations = 'consultations';
  static const doctorDashboard = 'doctor_dashboard';
  static const clinicAssistants = 'clinic_assistants';
  static const medicineGuide = 'medicine_guide';

  /// Boxes that hold the signed-in doctor's own data.
  /// They are cleared on logout.
  static const _doctorBoxes = [
    consultations,
    doctorDashboard,
    clinicAssistants,
    medicineGuide,
  ];

  static Future<void> init() async {
    await Hive.initFlutter();

    for (final name in [
      session,
      users,
      doctors,
      appointments,
      prescriptions,
      notifications,
      medicalRecords,
      ..._doctorBoxes,
    ]) {
      await Hive.openBox(name);
    }
  }

  static Box box(String name) => Hive.box(name);

  // ── Session ─────────────────────────────────────────────

  static const _roleKey = 'role';

  /// Saved role, or null on first launch / after logout.
  static UserRole? get role =>
      UserRole.parse(box(session).get(_roleKey) as String?);

  static Future<void> saveRole(UserRole role) =>
      box(session).put(_roleKey, role.name);

  // ── Remember me ─────────────────────────────────────────

  static const _rememberKey = 'remember';

  static bool get remember =>
      box(session).get(_rememberKey, defaultValue: false) as bool;

  static Future<void> saveRemember(bool value) =>
      box(session).put(_rememberKey, value);

  // ── API token ───────────────────────────────────────────

  static const _tokenKey = 'access_token';

  static String? get accessToken =>
      box(session).get(_tokenKey) as String?;

  static Future<void> saveToken(String token) =>
      box(session).put(_tokenKey, token);

  // ── Logout ──────────────────────────────────────────────

  static Future<void> logout() async {
    await box(session).delete(_roleKey);
    await box(session).delete(_tokenKey);
    await box(session).delete(_rememberKey);

    await box(users).clear();
    // Clear doctor's private data.
    for (final name in _doctorBoxes) {
      await box(name).clear();
    }
  }
}
