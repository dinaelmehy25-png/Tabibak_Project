import 'package:hive_flutter/hive_flutter.dart';

import '../constants/user_role.dart';

/// Local database (Hive). Call [init] once in main() before runApp.
///
/// Models are stored as plain Maps (`toMap()` / `fromMap()`), so no code
/// generation is needed:
///   `HiveService.box(HiveService.users).put(id, user.toMap());`
///   `UserModel.fromMap(HiveService.box(HiveService.users).get(id));`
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
    ]) {
      await Hive.openBox(name);
    }
  }

  static Box box(String name) => Hive.box(name);

  // ── Session (who is signed in) ─────────────────────────────────────────
  static const _roleKey = 'role';

  /// Saved role, or null on first launch / after logout.
  static UserRole? get role =>
      UserRole.parse(box(session).get(_roleKey) as String?);

  static Future<void> saveRole(UserRole role) =>
      box(session).put(_roleKey, role.name);

  // ── Remember Me ──────────────────────────────────────────────
  static const _rememberMeKey = 'remember_me';

  static bool get rememberMe =>
      box(session).get(_rememberMeKey, defaultValue: false) as bool;

  static Future<void> saveRememberMe(bool value) =>
      box(session).put(_rememberMeKey, value);


  // ── API token (used by DioClient once the API is connected) ───────────
  static const _tokenKey = 'access_token';

  static String? get accessToken => box(session).get(_tokenKey) as String?;

  static Future<void> saveToken(String token) =>
      box(session).put(_tokenKey, token);

  static Future<void> logout() async {
    await box(session).delete(_roleKey);
    await box(session).delete(_tokenKey);
  }
}
