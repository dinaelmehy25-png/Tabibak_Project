// رسائل الأخطاء المشتركة بين كيوبتات الدخول والتسجيل واستعادة كلمة المرور

import '../../../core/localization/locale_cubit.dart';

/// طلب دكتور رفضه الأدمن (reviewStatus == rejected) أو حساب أوقفه الأدمن
/// (reviewStatus == suspended): رسالة مع السبب المحفوظ. null يعني مش
/// مرفوض ولا موقوف، فيفضل عرض «قيد المراجعة» زي ما هو.
/// بتتستخدم في الدخول العادي وجوجل وفيسبوك.
String? rejectionMessage(Map<String, dynamic> data) {
  final status = data['reviewStatus'];
  if (status != 'rejected' && status != 'suspended') return null;
  final r = data['rejectionReason'];
  final reason = r is String ? r.trim() : '';
  final head = status == 'suspended'
      ? LocaleCubit.strings.authSuspended
      : LocaleCubit.strings.authRejected;
  return reason.isEmpty ? head : LocaleCubit.strings.authReasonLine(head, reason);
}

String authMessage(String code, {bool forgot = false}) => switch (code) {
  'user-not-found' when forgot =>
  LocaleCubit.strings.errUserNotFound,
  'invalid-credential' ||
  'user-not-found' ||
  'wrong-password' =>
  LocaleCubit.strings.errWrongCredentials,
  'email-already-in-use' => LocaleCubit.strings.errEmailInUse,
  'account-exists-with-different-credential' =>
  LocaleCubit.strings.errDifferentCredential,
  'weak-password' => LocaleCubit.strings.errWeakPassword,
  'invalid-email' => LocaleCubit.strings.errInvalidEmail,
  'user-disabled' => LocaleCubit.strings.errUserDisabled,
  'operation-not-allowed' => LocaleCubit.strings.errOperationNotAllowed,
  'network-request-failed' => LocaleCubit.strings.errNoInternet,
  'too-many-requests' =>
  LocaleCubit.strings.errTooManyRequests,
  _ => LocaleCubit.strings.errGeneric,
};
