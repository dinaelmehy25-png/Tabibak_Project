import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive preferences only (never tokens).
class AppPrefs {
  AppPrefs(this._p);
  final SharedPreferences _p;

  static const _role = 'role';
  static const _locale = 'locale';
  static const _remember = 'remember_me';

  String? get role => _p.getString(_role);
  Future<void> setRole(String? v) =>
      v == null ? _p.remove(_role) : _p.setString(_role, v);

  String get locale => _p.getString(_locale) ?? 'ar';
  Future<void> setLocale(String v) => _p.setString(_locale, v);

  bool get rememberMe => _p.getBool(_remember) ?? false;
  Future<void> setRememberMe(bool v) => _p.setBool(_remember, v);
}
