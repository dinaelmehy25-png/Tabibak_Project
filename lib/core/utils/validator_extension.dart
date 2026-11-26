/// Form validators as an extension on String?.
/// Each returns null when valid, or an error message.
///
///   validator: (v) => v.validateEgyptianPhone,
///   validator: (v) => v.validatePassword(min: 8),
///   validator: (v) => v.validateMatches(passwordController.text),
extension Validator on String? {
  String? get validateRequired =>
      (this == null || this!.trim().isEmpty) ? 'هذا الحقل مطلوب' : null;

  String? get validateEmail {
    if (validateRequired != null) return validateRequired;
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(this!.trim())
        ? null
        : 'البريد الإلكتروني غير صحيح';
  }

  String? validatePassword({int min = 8}) {
    if (this == null || this!.isEmpty) return 'أدخل كلمة المرور';
    return this!.length >= min ? null : 'كلمة المرور $min أحرف على الأقل';
  }

  String? validateMatches(String other,
          [String msg = 'كلمتا المرور غير متطابقتين']) =>
      this == other ? null : msg;

  /// Egyptian mobile without country code: 10 digits starting with 1.
  String? get validateEgyptianPhone =>
      RegExp(r'^1\d{9}$').hasMatch((this ?? '').trim())
          ? null
          : 'رقم غير صحيح (10 أرقام تبدأ بـ 1)';

  String? get validateNationalId =>
      RegExp(r'^\d{14}$').hasMatch((this ?? '').trim())
          ? null
          : 'الرقم القومي 14 رقماً';

  String? get validateFullName =>
      (this ?? '').trim().split(RegExp(r'\s+')).length >= 2
          ? null
          : 'أدخل الاسم الأول والأخير على الأقل';

  String? get validateAge {
    final n = int.tryParse((this ?? '').trim());
    return (n == null || n < 1 || n > 120) ? 'أدخل سناً صحيحاً' : null;
  }

  String? get validateOtp6 => RegExp(r'^\d{6}$').hasMatch(this ?? '')
      ? null
      : 'أدخل الرمز المكوّن من 6 أرقام';

  String? get validatePrice {
    final n = num.tryParse((this ?? '').trim());
    return (n == null || n <= 0) ? 'أدخل سعراً صحيحاً' : null;
  }
  /// Whole number inside [min]..[max] (inclusive). Default message is English
  /// to match the auth screens; pass [msg] to change it.
  String? validateIntBetween(int min, int max,
      [String msg = 'أدخل رقمًا صحيحًا']) {
    final n = int.tryParse((this ?? '').trim());
    return (n == null || n < min || n > max) ? msg : null;
  }

  /// Syndicate license number: letters, digits, - / # , at least 4 chars.
  String? get validateLicenseNumber {
    final value = (this ?? '').trim();
    if (value.isEmpty) return 'من فضلك أدخل رقم الترخيص';
    return RegExp(r'^[A-Za-z0-9\-/#]{4,}$').hasMatch(value)
        ? null
        : 'أدخل رقم ترخيص صحيح';
  }
}
