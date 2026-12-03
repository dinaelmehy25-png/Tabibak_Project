// رسائل الأخطاء المشتركة بين كيوبتات الدخول والتسجيل واستعادة كلمة المرور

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
      ? 'تم إيقاف حسابك من الإدارة.'
      : 'تم رفض طلب انضمامك.';
  return reason.isEmpty ? head : '$head\nالسبب: $reason';
}

String authMessage(String code, {bool forgot = false}) => switch (code) {
  'user-not-found' when forgot =>
  'لا يوجد حساب بهذا البريد الإلكتروني',
  'invalid-credential' ||
  'user-not-found' ||
  'wrong-password' =>
  'البريد الإلكتروني أو كلمة المرور غير صحيحة',
  'email-already-in-use' => 'هذا البريد الإلكتروني مسجل بالفعل',
  'account-exists-with-different-credential' =>
  'هذا البريد مسجل بطريقة دخول أخرى',
  'weak-password' => 'كلمة المرور ضعيفة',
  'invalid-email' => 'البريد الإلكتروني غير صحيح',
  'user-disabled' => 'تم إيقاف هذا الحساب',
  'operation-not-allowed' => 'طريقة الدخول هذه غير مفعّلة حالياً',
  'network-request-failed' => 'لا يوجد اتصال بالإنترنت',
  'too-many-requests' =>
  'تم إجراء محاولات عديدة، يُرجى الانتظار قليلًا',
  _ => 'حدث خطأ، يُرجى المحاولة مرة أخرى',
};
