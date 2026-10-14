/// Pure form validators. Return null when valid, a message otherwise.
class Validators {
  Validators._();

  static String? required(String? v, [String msg = 'هذا الحقل مطلوب']) =>
      (v == null || v.trim().isEmpty) ? msg : null;

  static String? emailOrId(String? v,
      [String msg = 'Please enter your email or ID']) =>
      required(v, msg);

  static String? email(String? v, [String msg = 'البريد الإلكتروني غير صحيح']) {
    if (required(v) != null) return required(v);
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v!.trim()) ? null : msg;
  }

  static String? password(String? v, {int min = 8, String? msg}) {
    if (v == null || v.isEmpty) return msg ?? 'Please enter your password';
    return v.length >= min ? null : 'كلمة المرور $min أحرف على الأقل';
  }

  static String? Function(String?) matches(String Function() other,
          [String msg = 'كلمتا المرور غير متطابقتين']) =>
      (v) => v == other() ? null : msg;

  /// Egyptian mobile without country code: 10 digits starting with 1.
  static String? egyptianPhone(String? v) =>
      RegExp(r'^1\d{9}$').hasMatch((v ?? '').trim())
          ? null
          : 'رقم غير صحيح (10 أرقام تبدأ بـ 1)';

  static String? age(String? v) {
    final n = int.tryParse((v ?? '').trim());
    return (n == null || n < 0 || n > 120) ? 'أدخل سناً صحيحاً' : null;
  }

  static String? nationalId(String? v) =>
      RegExp(r'^\d{14}$').hasMatch((v ?? '').trim()) ? null : 'الرقم القومي 14 رقماً';

  static String? fullName(String? v) =>
      (v ?? '').trim().split(RegExp(r'\s+')).length >= 2
          ? null
          : 'أدخل الاسم الأول والأخير على الأقل';

  static String? otp6(String? v) =>
      RegExp(r'^\d{6}$').hasMatch(v ?? '') ? null : 'أدخل الرمز المكوّن من 6 أرقام';

  static String? price(String? v) {
    final n = num.tryParse((v ?? '').trim());
    return (n == null || n <= 0) ? 'أدخل سعراً صحيحاً' : null;
  }
}
