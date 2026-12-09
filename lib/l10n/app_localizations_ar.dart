// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'طبيبك';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get next => 'التالي';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get emptyTitle => 'لا توجد بيانات';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get authSuspended => 'تم إيقاف حسابك من الإدارة.';

  @override
  String get authRejected => 'تم رفض طلب انضمامك.';

  @override
  String authReasonLine(String head, String reason) {
    return '${head}\nالسبب: ${reason}';
  }

  @override
  String get errUserNotFound => 'لا يوجد حساب بهذا البريد الإلكتروني';

  @override
  String get errWrongCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errEmailInUse => 'هذا البريد الإلكتروني مسجل بالفعل';

  @override
  String get errDifferentCredential => 'هذا البريد مسجل بطريقة دخول أخرى';

  @override
  String get errWeakPassword => 'كلمة المرور ضعيفة';

  @override
  String get errInvalidEmail => 'البريد الإلكتروني غير صحيح';

  @override
  String get errUserDisabled => 'تم إيقاف هذا الحساب';

  @override
  String get errOperationNotAllowed => 'طريقة الدخول هذه غير مفعّلة حالياً';

  @override
  String get errNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errTooManyRequests => 'تم إجراء محاولات عديدة، يُرجى الانتظار قليلًا';

  @override
  String get errGeneric => 'حدث خطأ، يُرجى المحاولة مرة أخرى';

  @override
  String get errLoginFailed => 'تعذر تسجيل الدخول';

  @override
  String get errRegistrationIncomplete => 'تسجيل هذا الحساب لم يكتمل. تواصل مع فريق التطبيق لمراجعة الحساب.';

  @override
  String get errNoAccountForEmail => 'لا يوجد حساب مسجل بهذا البريد. يُرجى إنشاء حساب جديد أولاً';

  @override
  String get errPendingReview => 'لا يزال حسابك قيد المراجعة من الإدارة.';

  @override
  String get errGoogleLogin => 'حدث خطأ أثناء تسجيل الدخول بجوجل، حاول مرة أخرى';

  @override
  String get errFacebookLoginFailed => 'تعذر تسجيل الدخول بفيسبوك، حاول مرة أخرى';

  @override
  String get errNoAccountForSocial => 'لا يوجد حساب مسجل بهذا الحساب. يُرجى إنشاء حساب جديد أولاً';

  @override
  String get errFacebookLogin => 'حدث خطأ أثناء تسجيل الدخول بفيسبوك، حاول مرة أخرى';

  @override
  String get errCreateAccount => 'تعذر إنشاء الحساب';

  @override
  String get errUploadSyndicateCard => 'يُرجى رفع بطاقة النقابة';

  @override
  String get errInviteLinkOrEmailUsed => 'تعذر ربط حسابك بالدعوة، أو البريد الإلكتروني مستخدم بحساب آخر';

  @override
  String get errEmailUsedByOther => 'هذا البريد الإلكتروني مستخدم بحساب آخر';

  @override
  String get errRegister => 'حدث خطأ أثناء التسجيل، يُرجى المحاولة مرة أخرى';

  @override
  String get errAccountExistsLogin => 'هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول';

  @override
  String get errGoogleConnect => 'حدث خطأ أثناء الاتصال بحساب Google';

  @override
  String get errFacebookConnect => 'حدث خطأ أثناء الاتصال بحساب فيسبوك';

  @override
  String get errGoogleSessionExpired => 'انتهت جلسة Google، يُرجى المحاولة مرة أخرى';

  @override
  String get errRegisterSessionExpired => 'انتهت جلسة التسجيل، يُرجى البدء من جديد';

  @override
  String get errAccountExists => 'هذا الحساب مسجل بالفعل';

  @override
  String get errCompleteRegistration => 'حدث خطأ أثناء إكمال التسجيل، يُرجى المحاولة مرة أخرى';

  @override
  String get errCreatedButFailedSocial => 'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس طريقة الدخول.';

  @override
  String get errCreatedButFailedEmail => 'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس البريد الإلكتروني.';

  @override
  String errCleanupFailed(String baseMessage) {
    return '${baseMessage}\nتعذر إلغاء التسجيل الناقص تلقائيًا. تواصل مع فريق التطبيق لمراجعة الحساب.';
  }

  @override
  String get errNotInvited => 'الإيميل ده مش مدعو من دكتور. اطلب من الدكتور يبعتلك دعوة على نفس الإيميل الأول.';

  @override
  String get errLogoutFailed => 'تعذر تسجيل الخروج. تأكد من الاتصال وحاول مرة أخرى.';

  @override
  String get errLogoutLocalWipeFailed => 'تم تسجيل الخروج لكن تعذر مسح بيانات الجلسة من الجهاز.';

  @override
  String get pickAccountTypeFirst => 'يُرجى اختيار نوع الحساب أولًا';

  @override
  String get accountTypeTitle => 'كيف ستستخدم طبيبك؟';

  @override
  String get accountTypeSubtitle => 'اختر نوع حسابك للبدء.';

  @override
  String get rolePatient => 'مريض';

  @override
  String get rolePatientDesc => 'أدِر سجلّك الصحي، واحجز المواعيد، وتواصل مع فريقك الطبي.';

  @override
  String get roleDoctor => 'طبيب';

  @override
  String get roleDoctorDesc => 'اطّلع على ملفات المرضى، وأدِر المواعيد، ونسّق الرعاية داخل الشبكة.';

  @override
  String get roleAssistant => 'مساعد';

  @override
  String get roleAssistantDesc => 'أدِر قائمة انتظار العيادة، واستقبل الحجوزات المباشرة، ونظّم جدول الطبيب اليومي.';

  @override
  String get linkResent => 'تم إرسال الرابط مرة أخرى';

  @override
  String get checkEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String checkEmailSentTo(String email) {
    return 'أرسلنا رابط إعادة تعيين كلمة المرور إلى\n${email}';
  }

  @override
  String get checkEmailInstructions => 'افتح الرابط، وأدخل كلمة المرور الجديدة، ثم عد وسجّل الدخول.\nوتحقق أيضًا من مجلد الرسائل غير المرغوب فيها.';

  @override
  String get resendLink => 'إعادة إرسال الرابط';

  @override
  String resendAfter(int seconds) {
    return 'إعادة الإرسال بعد ${seconds} ث';
  }

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordDesc => 'لا داعي للقلق. أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل إليك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل البريد الإلكتروني';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get rememberedPassword => 'تذكرت كلمة المرور؟ ';

  @override
  String get rememberMeRequired => 'لازم تعلّم على «تذكرني» الأول عشان تقدر تدخل';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get accountUnderReview => 'لا يزال حسابك قيد المراجعة';

  @override
  String get orContinueWith => 'أو تابع باستخدام';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get requestSentTitle => 'تم إرسال طلبك';

  @override
  String get requestSentBody => 'سنراجع بياناتك وبطاقة النقابة، وسيُفعَّل حسابك خلال 24 ساعة.';

  @override
  String get ok => 'حسنًا';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameHint => 'أدخل الاسم';

  @override
  String get age => 'العمر';

  @override
  String get ageHint => 'أدخل العمر';

  @override
  String get ageInvalid => 'أدخل عمرًا صحيحًا';

  @override
  String get gender => 'النوع';

  @override
  String get genderHint => 'اختر النوع';

  @override
  String get genderRequired => 'يرجى اختيار النوع';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get confirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get assistantInviteOnly => 'التسجيل كمساعد بالدعوة فقط: استخدم نفس البريد الإلكتروني الذي أرسل له الطبيب الدعوة.';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get professionalInfo => 'البيانات المهنية';

  @override
  String get specialty => 'التخصص';

  @override
  String get specialtyHint => 'اختر التخصص';

  @override
  String get specialtyRequired => 'يرجى اختيار التخصص';

  @override
  String get degree => 'الدرجة العلمية';

  @override
  String get degreeHint => 'اختر الدرجة العلمية';

  @override
  String get degreeRequired => 'يرجى اختيار الدرجة العلمية';

  @override
  String get licenseNumber => 'رقم ترخيص النقابة';

  @override
  String get licenseNumberHint => 'مثال: 129845';

  @override
  String get experienceYears => 'سنوات الخبرة';

  @override
  String get experienceYearsHint => 'أدخل عدد السنوات';

  @override
  String get doctorReviewNote => 'تُراجع حسابات الأطباء قبل التفعيل. نتحقق من رقم الترخيص وبطاقة النقابة، وعادةً يستغرق ذلك 24 ساعة.';

  @override
  String get syndicateCard => 'بطاقة النقابة';

  @override
  String get noFileSelected => 'لم يتم اختيار ملف (صورة أو PDF، بحد أقصى 5 ميجابايت)';

  @override
  String get upload => 'رفع';

  @override
  String get syndicateCardRequired => 'يرجى رفع بطاقة النقابة';

  @override
  String get iAgreeTo => 'أوافق على ';

  @override
  String get termsAndConditions => 'الشروط والأحكام';

  @override
  String get termsRequired => 'يرجى الموافقة على الشروط والأحكام';

  @override
  String get sessionCheckFailed => 'تعذر التحقق من الجلسة حاليًا';

  @override
  String get terms1Title => '1. تسجيل الحساب';

  @override
  String get terms1Body => 'يجب تقديم معلومات دقيقة وكاملة عند إنشاء الحساب. ويتحمل المستخدم مسؤولية الحفاظ على سرية بيانات حسابه.';

  @override
  String get terms2Title => '2. مسؤوليات المستخدم';

  @override
  String get terms2Body => 'يجب استخدام طبيبك بمسؤولية، ويُحظر تقديم معلومات غير صحيحة أو إساءة استخدام التطبيق.';

  @override
  String get terms3Title => '3. إخلاء المسؤولية الطبية';

  @override
  String get terms3Body => 'صُمم طبيبك لتسهيل التواصل بين المرضى والعاملين في المجال الصحي. وهو ليس بديلًا عن خدمات الطوارئ الطبية ولا عن الرأي الطبي المتخصص.';

  @override
  String get terms4Title => '4. مسؤوليات الطبيب';

  @override
  String get terms4Body => 'يجب على الأطباء تقديم بيانات مهنية دقيقة ووثائق اعتماد سارية. وقد تتطلب حسابات الأطباء التحقق منها قبل التفعيل.';

  @override
  String get terms5Title => '5. الموافقة على الحساب';

  @override
  String get terms5Body => 'قد تتطلب بعض الحسابات مراجعة إدارية قبل إتاحة جميع ميزات التطبيق.';

  @override
  String get terms6Title => '6. تعليق الحساب';

  @override
  String get terms6Body => 'يحتفظ طبيبك بالحق في تقييد أو تعليق الحسابات المخالفة لهذه الشروط.';

  @override
  String get terms7Title => '7. تعديل الشروط';

  @override
  String get terms7Body => 'قد نحدّث هذه الشروط عند الحاجة. ويُعد استمرار استخدام التطبيق موافقة على الشروط المحدّثة.';

  @override
  String get termsReadCarefully => 'يرجى القراءة بعناية';

  @override
  String get termsIntro => 'توضح الشروط التالية قواعد استخدام طبيبك.';

  @override
  String get termsGuide => 'دليلك لاستخدام طبيبك بأمان ومسؤولية.';

  @override
  String get termsWelcome => 'مرحبًا بك في طبيبك! بإنشاء حساب أو باستخدام التطبيق، فإنك توافق على الالتزام بهذه الشروط والأحكام.';

  @override
  String get termsAcknowledge => 'باستخدامك طبيبك، فإنك تقر بأنك قرأت هذه الشروط والأحكام ووافقت عليها.';

  @override
  String get backToSignup => 'العودة إلى إنشاء الحساب';

  @override
  String get errLocalWipeRetry => 'تعذر مسح بيانات الجلسة من الجهاز، حاول مرة أخرى.';

  @override
  String get errSignOutRetry => 'تعذر تسجيل الخروج من الحساب، حاول مرة أخرى.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String passwordMinLength(int min) {
    return 'كلمة المرور ${min} أحرف على الأقل';
  }

  @override
  String get invalidPhone10 => 'رقم غير صحيح (10 أرقام تبدأ بـ 1)';

  @override
  String get nationalId14 => 'الرقم القومي 14 رقماً';

  @override
  String get enterFullName => 'أدخل الاسم الأول والأخير على الأقل';

  @override
  String get enterValidAge => 'أدخل سناً صحيحاً';

  @override
  String get enterCode6 => 'أدخل الرمز المكوّن من 6 أرقام';

  @override
  String get enterValidPrice => 'أدخل سعراً صحيحاً';

  @override
  String get enterValidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get enterLicense => 'من فضلك أدخل رقم الترخيص';

  @override
  String get enterValidLicense => 'أدخل رقم ترخيص صحيح';
}
