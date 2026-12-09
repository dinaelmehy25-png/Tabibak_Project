import '../../core/localization/locale_cubit.dart';
/// Form validators as an extension on String?.
/// Each returns null when valid, or an error message.
///
///   validator: (v) => v.validateEgyptianPhone,
///   validator: (v) => v.validatePassword(min: 8),
///   validator: (v) => v.validateMatches(passwordController.text),
extension Validator on String? {
  String? get validateRequired =>
      (this == null || this!.trim().isEmpty) ? LocaleCubit.strings.fieldRequired : null;

  String? get validateEmail {
    if (validateRequired != null) return validateRequired;
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(this!.trim())
        ? null
        : LocaleCubit.strings.errInvalidEmail;
  }

  String? validatePassword({int min = 8}) {
    if (this == null || this!.isEmpty) return LocaleCubit.strings.passwordHint;
    return this!.length >= min ? null : LocaleCubit.strings.passwordMinLength(min);
  }

  String? validateMatches(String other,
      [String? msg]) =>
      this == other ? null : (msg ?? LocaleCubit.strings.passwordsMismatch);

  /// Egyptian mobile without country code: 10 digits starting with 1.
  String? get validateEgyptianPhone =>
      RegExp(r'^1\d{9}$').hasMatch((this ?? '').trim())
          ? null
          : LocaleCubit.strings.invalidPhone10;

  String? get validateNationalId =>
      RegExp(r'^\d{14}$').hasMatch((this ?? '').trim())
          ? null
          : LocaleCubit.strings.nationalId14;

  String? get validateFullName =>
      (this ?? '').trim().split(RegExp(r'\s+')).length >= 2
          ? null
          : LocaleCubit.strings.enterFullName;

  String? get validateAge {
    final n = int.tryParse((this ?? '').trim());
    return (n == null || n < 1 || n > 120) ? LocaleCubit.strings.enterValidAge : null;
  }

  String? get validateOtp6 => RegExp(r'^\d{6}$').hasMatch(this ?? '')
      ? null
      : LocaleCubit.strings.enterCode6;

  String? get validatePrice {
    final n = num.tryParse((this ?? '').trim());
    return (n == null || n <= 0) ? LocaleCubit.strings.enterValidPrice : null;
  }
  /// Whole number inside [min]..[max] (inclusive). Default message is English
  /// to match the auth screens; pass [msg] to change it.
  String? validateIntBetween(int min, int max,
      [String? msg]) {
    final n = int.tryParse((this ?? '').trim());
    return (n == null || n < min || n > max)
        ? (msg ?? LocaleCubit.strings.enterValidNumber)
        : null;
  }

  /// Syndicate license number: letters, digits, - / # , at least 4 chars.
  String? get validateLicenseNumber {
    final value = (this ?? '').trim();
    if (value.isEmpty) return LocaleCubit.strings.enterLicense;
    return RegExp(r'^[A-Za-z0-9\-/#]{4,}$').hasMatch(value)
        ? null
        : LocaleCubit.strings.enterValidLicense;
  }
}
