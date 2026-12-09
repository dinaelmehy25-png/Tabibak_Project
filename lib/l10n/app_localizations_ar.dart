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
    return '$head\nالسبب: $reason';
  }

  @override
  String get errUserNotFound => 'لا يوجد حساب بهذا البريد الإلكتروني';

  @override
  String get errWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة';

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
  String get errTooManyRequests =>
      'تم إجراء محاولات عديدة، يُرجى الانتظار قليلًا';

  @override
  String get errGeneric => 'حدث خطأ، يُرجى المحاولة مرة أخرى';

  @override
  String get errLoginFailed => 'تعذر تسجيل الدخول';

  @override
  String get errRegistrationIncomplete =>
      'تسجيل هذا الحساب لم يكتمل. تواصل مع فريق التطبيق لمراجعة الحساب.';

  @override
  String get errNoAccountForEmail =>
      'لا يوجد حساب مسجل بهذا البريد. يُرجى إنشاء حساب جديد أولاً';

  @override
  String get errPendingReview => 'لا يزال حسابك قيد المراجعة من الإدارة.';

  @override
  String get errGoogleLogin =>
      'حدث خطأ أثناء تسجيل الدخول بجوجل، حاول مرة أخرى';

  @override
  String get errFacebookLoginFailed =>
      'تعذر تسجيل الدخول بفيسبوك، حاول مرة أخرى';

  @override
  String get errNoAccountForSocial =>
      'لا يوجد حساب مسجل بهذا الحساب. يُرجى إنشاء حساب جديد أولاً';

  @override
  String get errFacebookLogin =>
      'حدث خطأ أثناء تسجيل الدخول بفيسبوك، حاول مرة أخرى';

  @override
  String get errCreateAccount => 'تعذر إنشاء الحساب';

  @override
  String get errUploadSyndicateCard => 'يُرجى رفع بطاقة النقابة';

  @override
  String get errInviteLinkOrEmailUsed =>
      'تعذر ربط حسابك بالدعوة، أو البريد الإلكتروني مستخدم بحساب آخر';

  @override
  String get errEmailUsedByOther => 'هذا البريد الإلكتروني مستخدم بحساب آخر';

  @override
  String get errRegister => 'حدث خطأ أثناء التسجيل، يُرجى المحاولة مرة أخرى';

  @override
  String get errAccountExistsLogin =>
      'هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول';

  @override
  String get errGoogleConnect => 'حدث خطأ أثناء الاتصال بحساب Google';

  @override
  String get errFacebookConnect => 'حدث خطأ أثناء الاتصال بحساب فيسبوك';

  @override
  String get errGoogleSessionExpired =>
      'انتهت جلسة Google، يُرجى المحاولة مرة أخرى';

  @override
  String get errRegisterSessionExpired =>
      'انتهت جلسة التسجيل، يُرجى البدء من جديد';

  @override
  String get errAccountExists => 'هذا الحساب مسجل بالفعل';

  @override
  String get errCompleteRegistration =>
      'حدث خطأ أثناء إكمال التسجيل، يُرجى المحاولة مرة أخرى';

  @override
  String get errCreatedButFailedSocial =>
      'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس طريقة الدخول.';

  @override
  String get errCreatedButFailedEmail =>
      'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس البريد الإلكتروني.';

  @override
  String errCleanupFailed(String baseMessage) {
    return '$baseMessage\nتعذر إلغاء التسجيل الناقص تلقائيًا. تواصل مع فريق التطبيق لمراجعة الحساب.';
  }

  @override
  String get errNotInvited =>
      'الإيميل ده مش مدعو من دكتور. اطلب من الدكتور يبعتلك دعوة على نفس الإيميل الأول.';

  @override
  String get errLogoutFailed =>
      'تعذر تسجيل الخروج. تأكد من الاتصال وحاول مرة أخرى.';

  @override
  String get errLogoutLocalWipeFailed =>
      'تم تسجيل الخروج لكن تعذر مسح بيانات الجلسة من الجهاز.';

  @override
  String get pickAccountTypeFirst => 'يُرجى اختيار نوع الحساب أولًا';

  @override
  String get accountTypeTitle => 'كيف ستستخدم طبيبك؟';

  @override
  String get accountTypeSubtitle => 'اختر نوع حسابك للبدء.';

  @override
  String get rolePatient => 'مريض';

  @override
  String get rolePatientDesc =>
      'أدِر سجلّك الصحي، واحجز المواعيد، وتواصل مع فريقك الطبي.';

  @override
  String get roleDoctor => 'طبيب';

  @override
  String get roleDoctorDesc =>
      'اطّلع على ملفات المرضى، وأدِر المواعيد، ونسّق الرعاية داخل الشبكة.';

  @override
  String get roleAssistant => 'مساعد';

  @override
  String get roleAssistantDesc =>
      'أدِر قائمة انتظار العيادة، واستقبل الحجوزات المباشرة، ونظّم جدول الطبيب اليومي.';

  @override
  String get linkResent => 'تم إرسال الرابط مرة أخرى';

  @override
  String get checkEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String checkEmailSentTo(String email) {
    return 'أرسلنا رابط إعادة تعيين كلمة المرور إلى\n$email';
  }

  @override
  String get checkEmailInstructions =>
      'افتح الرابط، وأدخل كلمة المرور الجديدة، ثم عد وسجّل الدخول.\nوتحقق أيضًا من مجلد الرسائل غير المرغوب فيها.';

  @override
  String get resendLink => 'إعادة إرسال الرابط';

  @override
  String resendAfter(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordDesc =>
      'لا داعي للقلق. أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل إليك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل البريد الإلكتروني';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get rememberedPassword => 'تذكرت كلمة المرور؟ ';

  @override
  String get rememberMeRequired =>
      'لازم تعلّم على «تذكرني» الأول عشان تقدر تدخل';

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
  String get requestSentBody =>
      'سنراجع بياناتك وبطاقة النقابة، وسيُفعَّل حسابك خلال 24 ساعة.';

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
  String get assistantInviteOnly =>
      'التسجيل كمساعد بالدعوة فقط: استخدم نفس البريد الإلكتروني الذي أرسل له الطبيب الدعوة.';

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
  String get doctorReviewNote =>
      'تُراجع حسابات الأطباء قبل التفعيل. نتحقق من رقم الترخيص وبطاقة النقابة، وعادةً يستغرق ذلك 24 ساعة.';

  @override
  String get syndicateCard => 'بطاقة النقابة';

  @override
  String get noFileSelected =>
      'لم يتم اختيار ملف (صورة أو PDF، بحد أقصى 5 ميجابايت)';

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
  String get terms1Body =>
      'يجب تقديم معلومات دقيقة وكاملة عند إنشاء الحساب. ويتحمل المستخدم مسؤولية الحفاظ على سرية بيانات حسابه.';

  @override
  String get terms2Title => '2. مسؤوليات المستخدم';

  @override
  String get terms2Body =>
      'يجب استخدام طبيبك بمسؤولية، ويُحظر تقديم معلومات غير صحيحة أو إساءة استخدام التطبيق.';

  @override
  String get terms3Title => '3. إخلاء المسؤولية الطبية';

  @override
  String get terms3Body =>
      'صُمم طبيبك لتسهيل التواصل بين المرضى والعاملين في المجال الصحي. وهو ليس بديلًا عن خدمات الطوارئ الطبية ولا عن الرأي الطبي المتخصص.';

  @override
  String get terms4Title => '4. مسؤوليات الطبيب';

  @override
  String get terms4Body =>
      'يجب على الأطباء تقديم بيانات مهنية دقيقة ووثائق اعتماد سارية. وقد تتطلب حسابات الأطباء التحقق منها قبل التفعيل.';

  @override
  String get terms5Title => '5. الموافقة على الحساب';

  @override
  String get terms5Body =>
      'قد تتطلب بعض الحسابات مراجعة إدارية قبل إتاحة جميع ميزات التطبيق.';

  @override
  String get terms6Title => '6. تعليق الحساب';

  @override
  String get terms6Body =>
      'يحتفظ طبيبك بالحق في تقييد أو تعليق الحسابات المخالفة لهذه الشروط.';

  @override
  String get terms7Title => '7. تعديل الشروط';

  @override
  String get terms7Body =>
      'قد نحدّث هذه الشروط عند الحاجة. ويُعد استمرار استخدام التطبيق موافقة على الشروط المحدّثة.';

  @override
  String get termsReadCarefully => 'يرجى القراءة بعناية';

  @override
  String get termsIntro => 'توضح الشروط التالية قواعد استخدام طبيبك.';

  @override
  String get termsGuide => 'دليلك لاستخدام طبيبك بأمان ومسؤولية.';

  @override
  String get termsWelcome =>
      'مرحبًا بك في طبيبك! بإنشاء حساب أو باستخدام التطبيق، فإنك توافق على الالتزام بهذه الشروط والأحكام.';

  @override
  String get termsAcknowledge =>
      'باستخدامك طبيبك، فإنك تقر بأنك قرأت هذه الشروط والأحكام ووافقت عليها.';

  @override
  String get backToSignup => 'العودة إلى إنشاء الحساب';

  @override
  String get errLocalWipeRetry =>
      'تعذر مسح بيانات الجلسة من الجهاز، حاول مرة أخرى.';

  @override
  String get errSignOutRetry => 'تعذر تسجيل الخروج من الحساب، حاول مرة أخرى.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String passwordMinLength(int min) {
    return 'كلمة المرور $min أحرف على الأقل';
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

  @override
  String get chooseASuitableDay => 'اختر اليوم المناسب';

  @override
  String get visitType => 'نوع الكشف';

  @override
  String get theClinicIsTemporarilyClosed =>
      'العيادة مقفولة مؤقتًا، الحجز هيفتح لما الدكتور يفتحها تاني';

  @override
  String get bookANewAppointment => 'حجز موعد جديد';

  @override
  String get noAppointmentsAvailableToBook => 'مفيش مواعيد متاحة للحجز';

  @override
  String get theDoctorHasNotPublished =>
      'الدكتور لسه منشرش جدول مواعيده. جرّب تاني بعدين.';

  @override
  String get availableTimes => 'المواعيد المتاحة';

  @override
  String get noTimesAvailableOnThis => 'مفيش مواعيد متاحة في اليوم ده';

  @override
  String get pickAnotherDayOrCheck => 'اختار يوم تاني أو راجع جدول الدكتور.';

  @override
  String get available => 'متاح';

  @override
  String get selected => 'محدد';

  @override
  String get booked => 'محجوز';

  @override
  String get clinicTemporarilyClosed => 'العيادة مقفولة مؤقتًا';

  @override
  String get theDoctorHasTemporarilyClosed =>
      'الدكتور قافل الحجز مؤقتًا، فمش متاح حجز جديد ولا انضمام لقائمة الانتظار دلوقتي. مواعيدك المؤكدة زي ما هي، وقائمة الانتظار الحالية مش بتتأثر.';

  @override
  String get isTheTimeYouWant =>
      'الموعد المطلوب مكتمل؟ انضم لقائمة الانتظار الذكية';

  @override
  String get weWillSendYouAn =>
      'سنرسل لك إشعاراً فورياً بمجرد إلغاء أي مريض لحجزه، لتأكيد دخولك تلقائياً.';

  @override
  String get youJoinedTheSmartWaitlist =>
      'تم الانضمام لقائمة الانتظار الذكية وحفظها في مواعيدي';

  @override
  String get joinTheSmartWaitlist => 'الانضمام لقائمة الانتظار الذكية';

  @override
  String get clinicVisit => 'كشف في العيادة';

  @override
  String get payOnline => 'الدفع أونلاين';

  @override
  String get payAtTheClinic => 'الدفع في العيادة';

  @override
  String get selectedTime => 'الموعد المحدد';

  @override
  String get notSelectedYet => 'لم يتم التحديد بعد';

  @override
  String get total => 'الإجمالي';

  @override
  String egp(Object p1) {
    return '$p1 ج.م';
  }

  @override
  String get theBookingRequestWasSent =>
      'تم إرسال طلب الحجز للعيادة، وهيوصلك إشعار بالتأكيد';

  @override
  String get thisTimeHasPassedChoose => 'المعاد ده عدّى، اختر موعداً تاني';

  @override
  String get chooseATimeToContinue => 'اختر موعداً للمتابعة';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get confirmBookingAndGoTo => 'تأكيد الحجز والإحالة للدفع';

  @override
  String get viewMyAppointments => 'عرض مواعيدي';

  @override
  String get anErrorOccurred => 'حدث خطأ';

  @override
  String get doctorProfile => 'الملف الشخصي للطبيب';

  @override
  String get consultationFee => 'سعر الكشف';

  @override
  String get arriveBeforeTheAppointment => 'الحضور قبل الموعد';

  @override
  String get s15Minutes => '15 دقيقة';

  @override
  String get experience => 'الخبرة';

  @override
  String years(Object p1) {
    return '+$p1 سنة';
  }

  @override
  String get patients => 'المرضى';

  @override
  String patients2(Object p1) {
    return '+$p1 مريض';
  }

  @override
  String get aboutTheDoctor => 'عن الطبيب';

  @override
  String get addressAndClinic => 'العنوان والعيادة';

  @override
  String get doctorBio => 'نبذة عن الطبيب';

  @override
  String get servicesOffered => 'الخدمات المقدمة';

  @override
  String get clinicAddress => 'عنوان العيادة';

  @override
  String get workingHours => 'مواعيد العمل';

  @override
  String get visit => ' / كشف';

  @override
  String get bookAVisitNow => '📅 احجز كشف الآن';

  @override
  String get governorate => 'المحافظة';

  @override
  String get allGovernorates => 'كل المحافظات';

  @override
  String get allSpecialties => 'كل التخصصات';

  @override
  String get doctorsAndClinicsDirectory => 'دليل الأطباء والعيادات';

  @override
  String get anUnexpectedErrorOccurred => 'حدث خطأ غير متوقع';

  @override
  String foundDoctors(Object p1) {
    return 'تم العثور على $p1 طبيب';
  }

  @override
  String get searchByDoctorHospitalOr =>
      'ابحث باسم الطبيب، المستشفى، أو المنطقة...';

  @override
  String expectedWaitMinutes(Object p1) {
    return 'وقت الانتظار المتوقع: $p1 دقيقة';
  }

  @override
  String get nearYou => '(قريب منك)';

  @override
  String km(Object p1) {
    return '($p1 كم)';
  }

  @override
  String feeEgp(Object p1) {
    return 'الكشف: $p1 ج.م';
  }

  @override
  String get details => 'التفاصيل';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get noMatchingResultsTryChanging =>
      'لا توجد نتائج مطابقة، جرّب تعديل الفلاتر';

  @override
  String get couldNotDisplayTheFile => 'تعذر عرض الملف';

  @override
  String get illustrativeDocumentPreview => 'معاينة توضيحية للمستند';

  @override
  String get close => 'إغلاق';

  @override
  String get liveUpdate => 'تحديث مباشر';

  @override
  String get yourNumber => 'رقم دورك';

  @override
  String nowServing(Object p1) {
    return 'الدور الحالي بالداخل: $p1';
  }

  @override
  String get waitingRoomOrder => 'ترتيب الحالات بصالة الانتظار';

  @override
  String get upcomingAppointments => 'المواعيد القادمة';

  @override
  String get activeWaitlist => 'قائمة الانتظار النشطة';

  @override
  String get pastCancelledAppointments => 'المواعيد السابقة / الملغاة';

  @override
  String upcomingAppointments2(Object p1) {
    return 'المواعيد القادمة ($p1)';
  }

  @override
  String activeWaitlist2(Object p1) {
    return 'قائمة الانتظار النشطة ($p1)';
  }

  @override
  String pastCancelledAppointments2(Object p1) {
    return 'المواعيد السابقة / الملغاة ($p1)';
  }

  @override
  String get noUpcomingAppointments => 'لا توجد مواعيد قادمة';

  @override
  String get bookYourFirstVisitWith =>
      'احجز كشفك الأول مع أفضل الأطباء بالقرب منك.';

  @override
  String get noActiveWaitlists => 'لا توجد قوائم انتظار نشطة';

  @override
  String get whenADoctorSTimes =>
      'عند امتلاء مواعيد طبيب، انضم لقائمة الانتظار وسنخبرك فور توفر موعد.';

  @override
  String get weWillNotifyYouAs =>
      'سنرسل لك إشعاراً فور توفر موعد، ولديك 10 دقائق لتأكيد الحجز قبل انتقاله للمريض التالي.';

  @override
  String get noPastOrCancelledAppointments => 'لا توجد مواعيد سابقة أو ملغاة';

  @override
  String get allYourPastAndCancelled =>
      'ستظهر هنا جميع مواعيدك السابقة والملغاة.';

  @override
  String get requestedDate => 'التاريخ المطلوب';

  @override
  String get status => 'الحالة';

  @override
  String get bookAndPayNow => 'احجز وادفع الآن';

  @override
  String get leaveTheWaitlist => 'الخروج من قائمة الانتظار';

  @override
  String get noTimeIsAvailableRight =>
      'لا يوجد موعد متاح حاليًا، هنفضل نبلغك أول ما يتاح';

  @override
  String get leaveTheWaitlist2 => 'الخروج من قائمة الانتظار؟';

  @override
  String get youWillLoseYourCurrent => 'ستفقد ترتيبك الحالي في القائمة.';

  @override
  String get back => 'رجوع';

  @override
  String get confirm => 'تأكيد';

  @override
  String get myAppointmentsAndWaitlist => 'مواعيدي وقائمة الانتظار';

  @override
  String get cancelAppointment => 'إلغاء الموعد';

  @override
  String doYouWantToCancel(Object p1) {
    return 'هل تريد إلغاء موعدك مع $p1؟';
  }

  @override
  String get medicalSpecialties => 'التخصصات الطبية';

  @override
  String get topRatedDoctors => 'أعلى الأطباء تقييماً';

  @override
  String get noMatchingDoctors => 'لا يوجد أطباء مطابقين';

  @override
  String get welcome => 'أهلاً بك 👋';

  @override
  String welcome2(Object p1) {
    return 'أهلاً بك، $p1 👋';
  }

  @override
  String get howAreYouFeelingToday => 'كيف تشعر اليوم؟';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get searchForADoctorSpecialty => 'ابحث عن طبيب، تخصص، أو عيادة...';

  @override
  String get filter => 'تصفية';

  @override
  String get bookYourVisitOnlineEasily => 'احجز كشفك أونلاين بسهولة 🩺';

  @override
  String get moreThan5000DoctorsAcross => 'أكثر من ٥٠٠٠ طبيب في كل أنحاء مصر';

  @override
  String get bookYourVisitEasily => 'احجز كشفك بسهولة 🩺';

  @override
  String get chooseYourDoctorAndTime =>
      'اختار دكتورك وموعدك من التطبيق في دقايق';

  @override
  String get trackingYourHealthIsEasier => 'متابعة صحتك أسهل 🧪';

  @override
  String get keepYourTestsAndScans => 'احفظ تحاليلك وأشعتك في سجلك الطبي';

  @override
  String get viewAll => 'عرض الكل ‹';

  @override
  String str(Object p1, Object p2) {
    return '$p1، $p2';
  }

  @override
  String get bookAnAppointment => 'احجز موعد';

  @override
  String get medicalRecordAndTests => 'السجل الطبي والتحاليل';

  @override
  String get search => 'بحث';

  @override
  String get searchForADocument => 'ابحث عن مستند...';

  @override
  String savedDocuments(Object p1) {
    return 'المستندات المحفوظة ($p1)';
  }

  @override
  String get noDocuments => 'لا توجد مستندات';

  @override
  String get deleteTheDocument => 'حذف المستند؟';

  @override
  String willBePermanentlyDeletedFrom(Object p1) {
    return 'سيتم حذف «$p1» نهائياً من سجلك الطبي.';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get documentDeleted => 'تم حذف المستند';

  @override
  String get theFileNoLongerExists => 'الملف لم يعد موجوداً على الجهاز';

  @override
  String get sharingStopped => 'تم إيقاف المشاركة';

  @override
  String documentSharedWith(Object p1) {
    return 'تمت مشاركة المستند مع $p1';
  }

  @override
  String get shareDocument => 'مشاركة المستند';

  @override
  String get chooseTheDoctorAllowedTo =>
      'اختر الطبيب المصرح له بالاطلاع على الملف.';

  @override
  String get noDoctorsAreAvailableTo => 'مفيش دكاترة متاحين للمشاركة دلوقتي.';

  @override
  String get stopSharing => 'إيقاف المشاركة';

  @override
  String get uploadingTheFile => 'جارٍ رفع الملف...';

  @override
  String get tapHereToUploadA => 'اضغط هنا لرفع تحليل أو أشعة جديدة';

  @override
  String get supportsPdfPngJpgFiles =>
      'يدعم ملفات PDF, PNG, JPG بحجم أقصى 5 ميجابايت';

  @override
  String get takeAPhotoWithThe => '📷 التقاط صورة بالكاميرا';

  @override
  String get chooseAFileFromThe => '📁 اختيار ملف من الجهاز';

  @override
  String get previewDocument => 'معاينة المستند 👁️';

  @override
  String sharedWith(Object p1) {
    return 'تمت المشاركة مع $p1';
  }

  @override
  String get notSharedYet => 'لم تتم المشاركة بعد';

  @override
  String get allYourMedicalFilesAre =>
      'جميع ملفاتك الطبية مشفرة ومحمية بالكامل، ولا يمكن لأحد الاطلاع عليها سوى الأطباء المصرح لهم أثناء الكشف';

  @override
  String get home => 'الرئيسية';

  @override
  String get myAppointments => 'مواعيدي';

  @override
  String get medicalRecord => 'السجل الطبي';

  @override
  String get account => 'الحساب';

  @override
  String yearsOld(Object p1, Object p2, Object p3, Object p4) {
    return '$p1 $p2 $p3 ($p4 سنة)';
  }

  @override
  String get signedOut => 'تم تسجيل الخروج';

  @override
  String get anErrorOccurredWhileLoading => 'حدث خطأ أثناء تحميل البيانات';

  @override
  String get saveOrCancelTheCurrent => 'احفظ أو ألغِ التعديل الحالي أولاً';

  @override
  String get changesSaved => 'تم حفظ التغييرات ✓';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get personalInformation => 'البيانات الشخصية';

  @override
  String get medicalInformation => 'المعلومات الطبية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get tabibakVersion100 => 'طبيبك · الإصدار 1.0.0';

  @override
  String get editProfilePhoto => 'تعديل صورة الملف الشخصي';

  @override
  String get takeAPhotoWithThe2 => 'التقاط صورة بالكاميرا';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get deletePhoto => 'حذف الصورة';

  @override
  String get photoDeleted => 'تم حذف الصورة';

  @override
  String get editing => 'جاري التعديل';

  @override
  String get edit => 'تعديل';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get mobileNumber => 'رقم الموبايل';

  @override
  String get cannotBeEdited => '(غير قابل للتعديل)';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get governorateCity => 'المحافظة / المدينة';

  @override
  String get bloodType => 'فصيلة الدم';

  @override
  String cm(Object p1) {
    return '$p1 سم';
  }

  @override
  String get height => 'الطول';

  @override
  String kg(Object p1) {
    return '$p1 كجم';
  }

  @override
  String get weight => 'الوزن';

  @override
  String get chronicConditions => 'الأمراض المزمنة';

  @override
  String get noChronicConditions => 'لا توجد أمراض مزمنة';

  @override
  String get signOut => 'تسجيل الخروج؟';

  @override
  String get youWillNeedToSign =>
      'هتحتاج تسجّل الدخول تاني عشان تشوف مواعيدك وسجلك الطبي.';

  @override
  String get signOut2 => 'تسجيل الخروج';

  @override
  String get language => 'اللغة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get done => 'تم';

  @override
  String get heightFrom50To250 => 'الطول من 50 إلى 250 سم';

  @override
  String get weightFrom2To300 => 'الوزن من 2 إلى 300 كجم';

  @override
  String get thisConditionIsAlreadyAdded => 'المرض موجود بالفعل';

  @override
  String get completeBloodTypeHeightAnd => 'كمّل فصيلة الدم والطول والوزن';

  @override
  String get chooseBloodType => 'اختار فصيلة الدم';

  @override
  String get cm2 => 'سم';

  @override
  String get kg2 => 'كجم';

  @override
  String get addAChronicCondition => 'أضف مرض مزمن';

  @override
  String get exampleDiabetes => 'مثال: سكر';

  @override
  String get add => 'إضافة';

  @override
  String get save => 'حفظ';

  @override
  String get s256BitEncrypted => 'bit-256 مشفر';

  @override
  String get completeSecurePaymentViaPaymob => 'إتمام الدفع الآمن عبر Paymob';

  @override
  String get cancelThePayment => 'إلغاء عملية الدفع؟';

  @override
  String get yourTimeWillBeHeld =>
      'سيتم الاحتفاظ بموعدك لمدة 10 دقائق فقط قبل إتاحته لمريض آخر.';

  @override
  String get continuePayment => 'متابعة الدفع';

  @override
  String get yesCancel => 'نعم، إلغاء';

  @override
  String at(Object p1, Object p2) {
    return '$p1 - الساعة $p2';
  }

  @override
  String get consultationFee2 => 'رسم الكشف';

  @override
  String get electronicServiceFee => 'رسوم الخدمة الإلكترونية';

  @override
  String get totalDue => 'الإجمالي المطلوب';

  @override
  String get debitCreditCards => 'بطاقات الخصم / الائتمان';

  @override
  String get eWallets => 'المحافظ الإلكترونية';

  @override
  String get allFinancialTransactionsAreFully =>
      'جميع المعاملات المالية تتم بأمان تام عبر بوابة Paymob المعتمدة من البنك المركزى المصري';

  @override
  String get thisIsADemoDesign =>
      'هذا نموذج تصميمي تجريبي — لا تُدخل بيانات بطاقة حقيقية.';

  @override
  String get pleaseCheckTheEntriesIn =>
      'يرجى التأكد من صحة المدخلات في الحقول المحددة';

  @override
  String payEgpNow(Object p1) {
    return 'ادفع $p1 ج.م الآن';
  }

  @override
  String get cancelAndReturnToAppointments =>
      '✕ إلغاء العملية والعودة للمواعيد';

  @override
  String get embeddedPaymentFormPaymob => 'نموذج دفع مضمّن (Paymob)';

  @override
  String get cardholderName => 'اسم صاحب البطاقة';

  @override
  String get cardholderNameIsRequired => 'اسم صاحب البطاقة مطلوب';

  @override
  String get cardNumber => 'رقم البطاقة';

  @override
  String get cardNumberIsRequired => 'رقم البطاقة مطلوب';

  @override
  String get cardNumberMustBe16 => 'رقم البطاقة يجب أن يكون 16 رقماً';

  @override
  String get expiryDateMmYy => 'تاريخ الانتهاء (MM/YY)';

  @override
  String get invalidDate => 'تاريخ غير صالح';

  @override
  String get securityCodeCvv => 'رمز الأمان CVV';

  @override
  String get invalidCode => 'رمز غير صحيح';

  @override
  String get saveCardDetailsForLater => 'حفظ بيانات البطاقة للتسهيل لاحقاً';

  @override
  String get vodafoneCashWalletNumber010 => 'رقم محفظة فودافون كاش (010)';

  @override
  String get instapayAddressOrNumberIpa => 'عنوان أو رقم إنستا باي (IPA)';

  @override
  String get orangeCashWalletNumber012 => 'رقم محفظة أورانج كاش (012)';

  @override
  String get etisalatCashWalletNumber011 => 'رقم محفظة اتصالات كاش (011)';

  @override
  String get vodafoneCash => 'فودافون كاش';

  @override
  String get instapay => 'إنستا باي';

  @override
  String get orangeCash => 'أورانج كاش';

  @override
  String get etisalatCash => 'اتصالات كاش';

  @override
  String get mobileWalletNumber => 'رقم محفظة الهاتف المحمول';

  @override
  String get pleaseEnterTheRequiredDetails => 'يرجى إدخال البيانات المطلوبة';

  @override
  String get pleaseEnterAValidVodafone =>
      'يرجى إدخال رقم فودافون صحيح يبدأ بـ 010 ومكون من 11 رقم';

  @override
  String get pleaseEnterAValidOrange =>
      'يرجى إدخال رقم أورانج صحيح يبدأ بـ 012 ومكون من 11 رقم';

  @override
  String get pleaseEnterAValidEtisalat =>
      'يرجى إدخال رقم اتصالات صحيح يبدأ بـ 011 ومكون من 11 رقم';

  @override
  String get pleaseEnterAValidInstapay =>
      'يرجى إدخال عنوان إنستا باي أو رقم هاتف صحيح';

  @override
  String get youWillGetAMessage =>
      'ستصلك رسالة على المحفظة لتأكيد العملية بالرقم السري.';

  @override
  String get paymentSuccessful => 'تم الدفع بنجاح';

  @override
  String yourBookingWithOnIs(Object p1, Object p2, Object p3) {
    return 'تم تأكيد حجزك مع $p1 يوم $p2 - $p3.';
  }

  @override
  String get securePaymobPaymentGateway => 'بوابة دفع Paymob الآمنة';

  @override
  String get completingTheTransactionViaPaymob =>
      'جارِ إتمام المعاملة عبر Paymob...';

  @override
  String get reviewTheBookingDetailsBefore =>
      'راجع بيانات الحجز قبل تأكيد الدفع التجريبي';

  @override
  String get doctor => 'الطبيب';

  @override
  String get appointment => 'الموعد';

  @override
  String get confirmDemoPayment => 'تأكيد الدفع التجريبي';

  @override
  String get thisIsADemoDesign2 =>
      'هذا نموذج تصميمي تجريبي — لن يتم خصم أموال حقيقية.';

  @override
  String yourAppointmentWithWasCancelled(Object p1) {
    return 'تم إلغاء موعدك مع $p1 ونقله للمواعيد السابقة/الملغاة';
  }

  @override
  String youLeftTheWaitlistOf(Object p1) {
    return 'تم الخروج من قائمة انتظار $p1';
  }

  @override
  String get liveQueueTracking => 'تتبع الطابور اللحظي';

  @override
  String get thisDoctorIsNotAvailable => 'الدكتور ده مش متاح دلوقتي';

  @override
  String get anErrorOccurredWhileLoading2 => 'حدث خطأ أثناء تحميل الصفحة';

  @override
  String get couldNotLoadDoctors => 'تعذر تحميل الأطباء';

  @override
  String get couldNotLoadTheProfile => 'تعذر تحميل الملف الشخصي';

  @override
  String get photoUpdated => 'تم تحديث الصورة';

  @override
  String get couldNotPickThePhoto => 'تعذر اختيار الصورة';

  @override
  String get youCannotCancelAnAppointment =>
      'مش ممكن تلغي الموعد قبل معاده بأقل من ساعتين';

  @override
  String get couldNotLoadTheSession => 'تعذّر تحميل بيانات الجلسة';

  @override
  String get medicinesAddedToTheCurrent => 'تمت إضافة الأدوية للروشتة الحالية';

  @override
  String get couldNotLoadTheDashboard => 'تعذّر تحميل لوحة التحكم';

  @override
  String get theClinicIsNowOpen => 'تم فتح العيادة للحجوزات';

  @override
  String get newBookingsAreNowClosed => 'تم إغلاق الحجوزات الجديدة';

  @override
  String get couldNotLoadTheMedical => 'تعذّر تحميل السجل الطبي';

  @override
  String get notesSaved => 'تم حفظ الملاحظات';

  @override
  String get couldNotSaveTheNotes => 'تعذّر حفظ الملاحظات';

  @override
  String get couldNotLoadThePrescription => 'تعذّر تحميل الروشتة';

  @override
  String get addAtLeastOneMedicine => 'أضف دواءً واحداً على الأقل';

  @override
  String prescriptionSavedAndSentTo(Object p1) {
    return 'تم حفظ وإرسال الروشتة للمريض $p1';
  }

  @override
  String get couldNotSaveThePrescription => 'تعذّر حفظ الروشتة';

  @override
  String get couldNotLoadTheData => 'تعذّر تحميل البيانات';

  @override
  String get noChangesToSave => 'لا توجد تغييرات للحفظ';

  @override
  String get changesSaved2 => 'تم حفظ التعديلات';

  @override
  String get couldNotSaveTheChanges => 'تعذّر حفظ التعديلات';

  @override
  String get changesCancelled => 'تم إلغاء التغييرات';

  @override
  String get couldNotLoadTheSchedule => 'تعذّر تحميل الجدول';

  @override
  String hoursAppliedToAllOpen(Object p1) {
    return 'تم تطبيق ساعات $p1 على كل الأيام المفتوحة.';
  }

  @override
  String get thisDateIsAlreadyAdded => 'التاريخ ده مضاف بالفعل.';

  @override
  String get dayOffAdded => 'تمت إضافة الإجازة.';

  @override
  String get defaultSettingsRestored => 'تمت إعادة الإعدادات الافتراضية.';

  @override
  String get checkTheHighlightedFieldsBefore =>
      'راجعي الحقول المحددة قبل الحفظ.';

  @override
  String get workScheduleSavedAndUpdated => 'تم حفظ وتحديث جدول العمل.';

  @override
  String get couldNotSaveTheSchedule => 'تعذّر حفظ الجدول';

  @override
  String get couldNotLoadTheMedicine => 'تعذّر تحميل قاعدة بيانات الأدوية';

  @override
  String get noPatientIsInThe => 'لا يوجد مريض داخل الكشف حاليًا';

  @override
  String get thePatientWillAppearHere =>
      'هيظهر المريض هنا أول ما المساعد يدخّله الكشف.';

  @override
  String get refresh => 'تحديث';

  @override
  String get lastPrescriptionIssuedToThe => 'آخر روشتة صُرفت للمريض';

  @override
  String get currentConsultationSession => 'جلسة الكشف الطبي الحالية';

  @override
  String sessionTimeMinutes(Object p1) {
    return '●  مدة الجلسة: $p1 دقيقة';
  }

  @override
  String yearsOld2(Object p1) {
    return '$p1 سنة';
  }

  @override
  String get openMedicalRecordAndScans => 'فتح السجل الطبي والأشعة';

  @override
  String get writeAnEPrescription => 'كتابة روشتة إلكترونية';

  @override
  String get addMedicinesDosesAndRequired =>
      'إضافة أدوية، جرعات، وتحاليل مطلوبة';

  @override
  String get createANewPrescription => 'إنشاء روشتة جديدة';

  @override
  String get addedToThePrescription => 'تمت الإضافة للروشتة';

  @override
  String get repeatThePreviousPrescription => 'إعادة تكرار الروشتة السابقة';

  @override
  String get referForFollowUpRequest => 'تحويل للمتابعة / طلب تحاليل';

  @override
  String get goToTestRequestsFollow => 'الانتقال إلى طلب التحاليل / المتابعة';

  @override
  String get endSessionAndCallThe => 'إنهاء الجلسة واستدعاء المريض التالي';

  @override
  String endTheSessionOf(Object p1) {
    return 'إنهاء جلسة $p1؟';
  }

  @override
  String get theNotesWillBeSaved =>
      'سيتم حفظ الملاحظات واستدعاء المريض التالي في الطابور.';

  @override
  String get confirmEnding => 'تأكيد الإنهاء';

  @override
  String callingTheNextPatientNumber(Object p1, Object p2) {
    return ' جارٍ استدعاء المريض التالي: $p1 (رقم $p2)';
  }

  @override
  String get sessionEnded => 'تم إنهاء الجلسة';

  @override
  String sessionTimeMinutes2(Object p1, Object p2) {
    return 'مدة الجلسة $p1 دقيقة.$p2';
  }

  @override
  String get startTheNextPatientS => 'بدء جلسة المريض التالي';

  @override
  String get showTheSessionAgain => 'عرض الجلسة من جديد';

  @override
  String get todayAtAGlance => 'نظرة سريعة على اليوم';

  @override
  String get todaySCases => 'حالات اليوم';

  @override
  String get cases => 'حالة';

  @override
  String seenWaiting(Object p1, Object p2) {
    return '$p1 تم الكشف • $p2 في الانتظار';
  }

  @override
  String get todaySCollection => 'تحصيل اليوم';

  @override
  String get egp2 => 'ج.م';

  @override
  String get cashAndOnline => 'كاش وأونلاين';

  @override
  String get thisWeekSCollection => 'تحصيل الأسبوع';

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get quickActions => 'الإجراءات السريعة';

  @override
  String get startANewConsultation => 'بدء كشف جديد';

  @override
  String get startWithTheNextCase => 'ابدأ بالحالة التالية في الدور';

  @override
  String get inviteAnAssistant => 'دعوة مساعد';

  @override
  String get sendAnInvitationToTheir => 'ابعت دعوة على إيميله';

  @override
  String get medicineGuide => 'دليل الأدوية';

  @override
  String get searchByNameOrIngredient => 'بحث بالاسم أو المادة';

  @override
  String get todaySAppointments => 'جدول مواعيد اليوم';

  @override
  String get clinicOpen => 'العيادة مفتوحة 🟢';

  @override
  String get clinicClosed => 'العيادة مغلقة 🔴';

  @override
  String get acceptingPatientsAndBookingsNow => 'تستقبل المرضى والحجوزات الآن';

  @override
  String get newBookingsAreTemporarilyPaused =>
      'الحجوزات الجديدة متوقفة مؤقتاً';

  @override
  String clinicClosed2(Object p1) {
    return '$p1: العيادة مقفولة';
  }

  @override
  String fromTo(Object p1, Object p2, Object p3) {
    return '$p1: من $p2 حتى $p3';
  }

  @override
  String get workingHours2 => 'ساعات العمل';

  @override
  String get sent => 'تم إرسال';

  @override
  String get enterTheAssistantSEmail =>
      'اكتب إيميل المساعد. لما يسجل بنفس الإيميل كمساعد هيتربط بيك تلقائيًا.';

  @override
  String get sending => 'جاري الإرسال...';

  @override
  String get sendInvitation => 'إرسال الدعوة';

  @override
  String get pendingInvitations => 'دعوات في الانتظار';

  @override
  String get cancelInvitation => 'إلغاء الدعوة';

  @override
  String get linkedAssistants => 'المساعدون المرتبطون';

  @override
  String get unlink => 'فك الارتباط';

  @override
  String get schedule => 'الجدول';

  @override
  String get myAccount => 'حسابي';

  @override
  String get createAnEPrescription => 'إنشاء روشتة إلكترونية';

  @override
  String get previewPrescription => 'معاينة الروشتة';

  @override
  String get diagnosis => 'التشخيص: ';

  @override
  String selectedMedicines(Object p1) {
    return 'الأدوية المحددة ($p1)';
  }

  @override
  String get medicineCatalog => 'كتالوج الأدوية';

  @override
  String get noMedicinesInThePrescription => 'لا توجد أدوية في الروشتة';

  @override
  String get addAMedicineOrSearch => 'أضف دواءً أو ابحث في كتالوج الأدوية.';

  @override
  String get addAnotherMedicine => 'إضافة دواء آخر';

  @override
  String get medicineName => 'اسم الدواء';

  @override
  String get deleteMedicine => 'حذف الدواء';

  @override
  String get timesPerDay => 'عدد المرات';

  @override
  String get treatmentDuration => 'مدة العلاج';

  @override
  String get instructionsWithFood => 'التعليمات مع الأكل';

  @override
  String get notes => 'ملاحظات';

  @override
  String get requiredTestsAndScansOptional =>
      'التحاليل والأشعة المطلوبة (اختياري)';

  @override
  String selected2(Object p1) {
    return '$p1 محدد';
  }

  @override
  String get enterAnotherTestOrScan => 'اكتب اسم تحليل أو أشعة أخرى';

  @override
  String get doctorSInstructions => 'تعليمات الطبيب';

  @override
  String get writeAdviceAndInstructionsFor => 'اكتب نصائح وتعليمات للمريض...';

  @override
  String get digitalSignature => 'التوقيع الرقمي';

  @override
  String get theStampAndSignatureAppear =>
      'يظهر الختم والتوقيع تلقائياً على الروشتة عند الحفظ والإرسال.';

  @override
  String get previewPrescriptionLayout => 'معاينة شكل الروشتة';

  @override
  String prescriptionSavedForPatient(Object p1) {
    return 'تم حفظ الروشتة للمريض $p1';
  }

  @override
  String get saveAndSendThePrescription => 'حفظ وإرسال الروشتة للمريض';

  @override
  String get age2 => 'السن';

  @override
  String get date => 'التاريخ';

  @override
  String get diagnosis2 => 'التشخيص';

  @override
  String get noMedicinesAddedYet => 'لم تتم إضافة أدوية بعد.';

  @override
  String note(Object p1) {
    return 'ملاحظة: $p1';
  }

  @override
  String get requiredTestsAndScans => 'المطلوب من تحاليل وأشعة';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get previewOnlyNotSavedYet => 'معاينة فقط، لم تُحفظ بعد';

  @override
  String get okBackToEditing => 'تمام، العودة للتعديل';

  @override
  String get pleaseCorrectTheHighlightedFields => 'يرجى تصحيح الحقول المظللة';

  @override
  String get profilePhoto => 'الصورة الشخصية';

  @override
  String get basicInformation => 'البيانات الأساسية';

  @override
  String get fullName2 => 'الاسم بالكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get nationalId => 'الرقم القومي';

  @override
  String get qualificationsAndDegree => 'المؤهلات والدرجة العلمية';

  @override
  String get mainSpecialty => 'التخصص الرئيسي';

  @override
  String get practiceLicenseNumber => 'رقم ترخيص مزاولة المهنة';

  @override
  String get writeAboutYourExperienceCareer =>
      'اكتب نبذة عن خبراتك ومسيرتك المهنية وأبرز إنجازاتك...';

  @override
  String get pricingAndAddress => 'تسعير الخدمات والعنوان';

  @override
  String get consultationFollowUpPrice => 'سعر الاستشارة / الإعادة';

  @override
  String get enterTheFollowUpPrice => 'أدخل سعر الإعادة';

  @override
  String get editPersonalAndProfessionalInformation =>
      'تعديل البيانات الشخصية والمهنية';

  @override
  String get saving => 'جارٍ الحفظ...';

  @override
  String get save2 => 'حفظ 💾';

  @override
  String get changeProfilePhoto => 'تغيير الصورة الشخصية';

  @override
  String get aFormalPhotoInMedical =>
      'يفضل صورة رسمية بالزي الطبي بحجم أقصى 5 ميجابايت';

  @override
  String get subSpecialties => 'التخصصات الفرعية';

  @override
  String get cancelChanges => 'إلغاء التغييرات';

  @override
  String get saveChangesAndRepublish => 'حفظ التعديلات وإعادة النشر';

  @override
  String get addASubSpecialty => 'إضافة تخصص فرعي';

  @override
  String get specialtyName => 'اسم التخصص';

  @override
  String get enterTheSpecialtyName => 'اكتب اسم التخصص';

  @override
  String get chooseTheDayOffDate => 'اختاري تاريخ الإجازة';

  @override
  String get select => 'اختيار';

  @override
  String get appointmentAndWorkScheduleSettings =>
      'إعدادات جدول المواعيد والعمل';

  @override
  String get notSaved => 'غير محفوظ';

  @override
  String get enterANumberFrom1 => 'أدخلي رقمًا من 1 إلى 60.';

  @override
  String theMaximumIsLargerThan(Object p1) {
    return 'الحد الأقصى أكبر من سعة أطول يوم ($p1 موعد).';
  }

  @override
  String get bookingStopsAutomaticallyWhenThis =>
      'يتوقف الحجز تلقائيًا عند الوصول لهذا العدد.';

  @override
  String get generalSessionSettings => 'إعدادات الجلسة العامة';

  @override
  String get visitDuration => 'مدة الكشف';

  @override
  String get maximumVisitsPatientsDay => 'أقصى عدد كشوفات (مريض/يوم)';

  @override
  String minutes(Object p1) {
    return '$p1 دقيقة';
  }

  @override
  String get setClinicDaysAndHours => 'تحديد أيام وساعات العيادة';

  @override
  String daysHoursPerWeek(Object p1, Object p2) {
    return '$p1 أيام · $p2 ساعة أسبوعيًا';
  }

  @override
  String get openForBooking => 'مفتوح للحجز';

  @override
  String get weeklyDayOffClosed => 'عطلة أسبوعية (مغلق)';

  @override
  String get dayOffClosed => 'يوم إجازة (مغلق)';

  @override
  String get startOfWork => 'بداية العمل';

  @override
  String get endOfWork => 'نهاية العمل';

  @override
  String get theEndTimeMustBe => 'وقت النهاية لازم يكون بعد وقت البداية.';

  @override
  String fitsVisitAppointments(Object p1) {
    return 'يتسع لـ $p1 موعد كشف';
  }

  @override
  String get applyToAllOpenDays => 'تطبيق على كل الأيام المفتوحة';

  @override
  String get upcomingDaysOffAndExceptions => 'الإجازات القادمة والاستثناءات';

  @override
  String get noUpcomingDaysOff => 'لا توجد إجازات قادمة.';

  @override
  String get addANewDayOff => 'إضافة إجازة جديدة';

  @override
  String get reasonForTheDayOff => 'سبب الإجازة (اختياري)';

  @override
  String get examplePersonalLeave => 'مثال: إجازة شخصية';

  @override
  String get dayOffDate => 'تاريخ الإجازة';

  @override
  String get addDayOff => 'إضافة الإجازة';

  @override
  String get resetToDefault => 'إعادة الضبط للافتراضي';

  @override
  String get saving2 => 'جارٍ الحفظ…';

  @override
  String checkFieldsBeforeSaving(Object p1) {
    return 'راجعي $p1 حقل قبل الحفظ';
  }

  @override
  String get saveAndUpdateTheWork => 'حفظ وتحديث جدول العمل';

  @override
  String get informationAndPricesAreFor =>
      'المعلومات والأسعار للاسترشاد فقط وقد تتغير. راجعي هيئة الدواء المصرية أو الصيدلي قبل الصرف.';

  @override
  String get startBySearchingForA => 'ابدئي بالبحث عن دواء';

  @override
  String get typeTheMedicineNameIn =>
      'اكتبي اسم الدواء بالعربي أو الإنجليزي أو المادة الفعالة، أو اختاري تصنيفًا.';

  @override
  String get noMedicinesMatchTheSearch => 'لا توجد أدوية مطابقة للبحث';

  @override
  String get tryChangingTheSearchTerm =>
      'جرّبي تغيير كلمة البحث أو اختيار تصنيف آخر.';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get egyptianMedicineAndAlternativesGuide =>
      'دليل الأدوية والبدائل المصرية';

  @override
  String medicinesAddedToThePrescription(Object p1) {
    return '📋 الأدوية المضافة للروشتة: $p1';
  }

  @override
  String get searchByMedicineNameOr => 'ابحث باسم الدواء أو المادة الفعالة...';

  @override
  String medicinesSelected(Object p1) {
    return 'تم اختيار $p1 أدوية';
  }

  @override
  String get confirmPrescription => 'تأكيد الروشتة';

  @override
  String medicinesAddedToThePrescription2(Object p1) {
    return 'تمت إضافة $p1 أدوية للروشتة';
  }

  @override
  String get previewOfTheListThat =>
      'معاينة القائمة التي ستُرسل إلى شاشة الروشتة الإلكترونية';

  @override
  String get addToPrescriptionAndGo => 'إضافة للروشتة والعودة';

  @override
  String get backToTheGuide => 'العودة إلى الدليل';

  @override
  String get activeIngredient => 'المادة الفعالة: ';

  @override
  String manufacturer(Object p1) {
    return 'الشركة: $p1';
  }

  @override
  String get priceNotAvailable => 'السعر غير متوفر';

  @override
  String get noAlternativesWithTheSame => 'لا توجد بدائل بنفس المادة الفعالة';

  @override
  String showAlternativesWithTheSame(Object p1) {
    return 'عرض البدائل بنفس المادة الفعالة ($p1)';
  }

  @override
  String get removeFromThePrescription => 'إزالة من الروشتة';

  @override
  String get addToTheCurrentPrescription => 'إضافة للروشتة الحالية';

  @override
  String get egyptianAlternativesAndEquivalents => 'البدائل والمثائل المصرية';

  @override
  String get originalMedicine => 'الدواء الأصلي';

  @override
  String saveEgp(Object p1) {
    return 'توفير $p1 ج.م';
  }

  @override
  String get selected3 => 'تم الاختيار';

  @override
  String get selectAsAlternative => 'اختيار كبديل';

  @override
  String alternativesShareTheSameActive(Object p1) {
    return 'البدائل بنفس المادة الفعالة فقط؛ تأكدي من التركيز والشكل الدوائي. $p1';
  }

  @override
  String get patient => 'المريض';

  @override
  String get dayOff => 'إجازة';

  @override
  String get pm => 'مساءً';

  @override
  String get am => 'صباحًا';

  @override
  String get couldNotLoadTodayS => 'تعذر تحميل بيانات اليوم';

  @override
  String get couldNotLoadTheQueue => 'تعذر تحميل الطابور';

  @override
  String get theClinicIsClosed => 'العيادة مغلقة';

  @override
  String get noPatientsWaiting => 'لا يوجد مرضى بالانتظار';

  @override
  String patientEnteredTheClinic(Object p1) {
    return 'دخل المريض #$p1 إلى العيادة';
  }

  @override
  String get couldNotLoadTheData2 => 'تعذر تحميل البيانات';

  @override
  String get dataSaved => 'تم حفظ البيانات';

  @override
  String get couldNotSaveTheData => 'تعذر حفظ البيانات، حاول مرة أخرى';

  @override
  String get photoChanged => 'تم تغيير الصورة';

  @override
  String get dataVerifiedThePasswordChange =>
      'تم التحقق من البيانات. تغيير كلمة المرور هيتفعّل لما نربطه بالسيرفر';

  @override
  String get theLiveQueueOnlyWorks =>
      'الطابور التفاعلي بيشتغل يوم الكشف بس — ده عرض ليوم جاي';

  @override
  String get finishTheCurrentVisitFirst => 'أنهِ الكشف الحالي أولاً';

  @override
  String get noPatientInside => 'لا يوجد مريض بالداخل';

  @override
  String get visitDoneAndPatientLeft =>
      'تم الكشف والخروج — جاهز لإدخال المريض التالي';

  @override
  String wasReturnedToTheQueue(Object p1) {
    return 'أُعيد $p1 إلى الطابور';
  }

  @override
  String get noNextPatient => 'لا يوجد مريض تالي';

  @override
  String get noOtherPatientIsWaiting =>
      'مفيش مريض تاني في الانتظار — مينفعش يترجّع';

  @override
  String wasMovedToTheFront(Object p1) {
    return 'أُعيد $p1 لأول قايمة الانتظار';
  }

  @override
  String get markedAsAbsent => 'سُجّل كغائب';

  @override
  String get enterAValidEmail => 'اكتب إيميل صحيح';

  @override
  String get invitationSentTheAssistantShould =>
      'تم إرسال الدعوة. المساعد يسجل بنفس الإيميل.';

  @override
  String get youAreNotAllowedTo =>
      'مش مسموح لك تبعت الدعوة دي (الإيميل ممكن يكون مدعو من دكتور تاني)';

  @override
  String get couldNotSendTheInvitation => 'تعذر إرسال الدعوة، جرّب تاني';

  @override
  String get invitationCancelled => 'تم إلغاء الدعوة';

  @override
  String get couldNotCancelTheInvitation => 'تعذر إلغاء الدعوة';

  @override
  String get assistantUnlinked => 'تم فك ارتباط المساعد';

  @override
  String get couldNotUnlink => 'تعذر فك الارتباط';

  @override
  String get couldNotLoadTheBooking => 'تعذر تحميل طلبات الحجز';

  @override
  String get couldNotConfirmYourAppointment => 'تعذر تأكيد موعدك';

  @override
  String get theClinicIsClosedOpen => 'العيادة مغلقة، افتحها الأول';

  @override
  String dailyCapacityIsFullPatients(Object p1) {
    return 'السعة اليومية اكتملت ($p1 مريض)';
  }

  @override
  String patientIsAlreadyInThe(Object p1) {
    return 'المريض $p1 موجود في الطابور بالفعل';
  }

  @override
  String get couldNotLoadTheRequests => 'تعذر تحميل الطلبات';

  @override
  String get couldNotAddThePatient => 'تعذر إضافة المريض للطابور، جرّب تاني';

  @override
  String sAppointmentConfirmedAndA(Object p1) {
    return 'تم تأكيد موعد $p1 وإرسال إشعار له';
  }

  @override
  String get noRequests => 'لا توجد طلبات';

  @override
  String get couldNotAcceptTheRequests => 'تعذر قبول الطلبات، جرّب تاني';

  @override
  String requestsAcceptedAndTheirAppointments(Object p1) {
    return 'تم قبول $p1 طلبات وتأكيد مواعيدها';
  }

  @override
  String requestsAcceptedAndFailedCapacity(Object p1, Object p2) {
    return 'تم قبول $p1 طلبات، و$p2 طلب متعذر (سعة/تكرار/خطأ إرسال)';
  }

  @override
  String apologySentTo(Object p1) {
    return 'أُرسل الاعتذار إلى $p1';
  }

  @override
  String filledInTheDataOf(Object p1) {
    return 'تم ملء بيانات $p1';
  }

  @override
  String get thisPatientIsAlreadyIn => 'المريض ده موجود في الطابور بالفعل';

  @override
  String get couldNotLoadTodayS2 => 'تعذر تحميل طابور اليوم، جرّب تاني';

  @override
  String get paidOnline => 'مدفوع أونلاين 🟢';

  @override
  String get cashAtTheClinic => 'كاش بالعيادة 🟡';

  @override
  String welcome3(Object p1) {
    return 'أهلاً بك يا $p1 👋';
  }

  @override
  String get clinicIsOpen => 'العيادة تعمل 🟢';

  @override
  String get theQueueIsOpenFor => 'الطابور مفتوح لاستقبال المرضى';

  @override
  String get theQueueIsPaused => 'الطابور متوقف مؤقتاً';

  @override
  String get todaySAttendance => 'حضور اليوم';

  @override
  String patients3(Object p1, Object p2) {
    return '$p1 / $p2 مريض';
  }

  @override
  String enteredWaiting(Object p1, Object p2) {
    return '$p1 دخلوا | $p2 في الانتظار';
  }

  @override
  String get cashCollected => 'تحصيل الكاش';

  @override
  String get finalAmountAtTheClinic => 'المبلغ النهائي بالعيادة';

  @override
  String get smartWaitlist => 'قائمة الانتظار الذكية';

  @override
  String patients4(Object p1) {
    return '$p1 مرضى';
  }

  @override
  String get waitingForOpenings => 'بانتظار الشواغر';

  @override
  String get newManualBooking => 'حجز يدوي جديد';

  @override
  String get manageTheQueue => 'إدارة الطابور';

  @override
  String get currentPatientInside => 'المريض الحالي بالداخل';

  @override
  String ticketInsideNow(Object p1) {
    return 'Ticket #$p1 - بالداخل الآن 🩺';
  }

  @override
  String callTheNextPatient(Object p1) {
    return '⏭️ استدعاء المريض التالي (#$p1)';
  }

  @override
  String get showLess => 'عرض أقل';

  @override
  String get showAll => 'عرض الكل ➔';

  @override
  String get noPatientsWaiting2 => 'لا يوجد مرضى في الانتظار';

  @override
  String get checkInANewWalk => '➕ تسجيل دخول مريض جديد (Walk-in)';

  @override
  String get clinicVisitPaidOnline => 'كشف في العيادة (دفع أونلاين)';

  @override
  String get clinicVisitPayAtThe => 'كشف في العيادة (دفع في العيادة)';

  @override
  String get youWillBeLoggedOut => 'هتخرج من حسابك على الجهاز ده.';

  @override
  String get couldNotLogOutPlease => 'تعذر تسجيل الخروج، حاول مرة أخرى';

  @override
  String get assistant => 'المساعد';

  @override
  String get city => 'المدينة';

  @override
  String get linkedDoctor => 'الطبيب المرتبط';

  @override
  String get notLinkedToADoctor => 'غير مرتبط بدكتور';

  @override
  String get languageSaved => 'تم حفظ اللغة';

  @override
  String at2(Object p1) {
    return '📅 الساعة $p1';
  }

  @override
  String at3(Object p1, Object p2) {
    return '📅 $p1 - الساعة $p2';
  }

  @override
  String rejectSRequest(Object p1) {
    return 'رفض طلب $p1';
  }

  @override
  String get writeTheReasonForRejection =>
      'اكتب سبب الرفض (أو اختر سبب جاهز) ليصل الاعتذار للمريض.';

  @override
  String get confirmCashBookings => 'تأكيد حجز الكاش';

  @override
  String pendingRequests(Object p1) {
    return 'قيد الانتظار: $p1 طلبات';
  }

  @override
  String get cashBookingsWaitingForYour =>
      'حجوزات كاش بانتظار تأكيدك. الحجز الأونلاين بيتأكد تلقائياً بعد الدفع.';

  @override
  String get noPendingBookingRequestsRight =>
      'لا توجد طلبات حجز معلقة حالياً!\\nجميع الحجوزات مؤكدة ✅';

  @override
  String get reloadTheDemoRequests => 'إعادة تحميل الطلبات التجريبية';

  @override
  String acceptAllInOneTap(Object p1) {
    return '✅ قبول الكل بنقرة واحدة ($p1)';
  }

  @override
  String get noRequestsInThisCategory => 'لا توجد طلبات في هذا التصنيف.';

  @override
  String get bookedFromTheApp => 'حجز من التطبيق 📱';

  @override
  String get viaTheWaitlist => 'عبر قائمة الانتظار 🔔';

  @override
  String egp3(Object p1, Object p2) {
    return '🩺 $p1 ($p2 ج.م)';
  }

  @override
  String get waitingForPaymentAtThe => 'بانتظار الدفع بالعيادة 🟡';

  @override
  String get acceptAndConfirmTheAppointment => '✅ قبول وتأكيد الموعد';

  @override
  String get rejectTheRequest => '❌ رفض الطلب';

  @override
  String get notificationMessageToThePatient => 'رسالة إشعار للمريض';

  @override
  String get writeACustomMessageTo => 'اكتب رسالة مخصصة للمريض…';

  @override
  String get sendApology => 'إرسال اعتذار 📨';

  @override
  String get liveQueueManagement => 'إدارة الطابور التفاعلي';

  @override
  String get liveUpdate2 => 'تحديث مباشر 🟢';

  @override
  String remainingPatients(Object p1) {
    return 'المتبقي: $p1 مرضى';
  }

  @override
  String get previewOfAnUpcomingDay =>
      'عرض ليوم قادم — إجراءات الطابور متاحة يوم الكشف بس';

  @override
  String get tapEnteredTheClinicNow =>
      'اضغط «دخل العيادة الآن» لإدخال المريض التالي';

  @override
  String currentPatientInsideTicket(Object p1) {
    return '🩺 المريض الحالي بالداخل - Ticket #$p1';
  }

  @override
  String get timeSpent => '⏱️ الوقت المستغرق:';

  @override
  String get visitDoneAndLeft => '✅ تم الكشف والخروج';

  @override
  String get waitOutsideBackToThe => '⏸️ انتظر خارجاً / إعادة للطابور';

  @override
  String get noOtherPatientsInThe => 'لا يوجد مرضى آخرون في الطابور.';

  @override
  String nextPatient(Object p1) {
    return 'المريض التالي #$p1';
  }

  @override
  String appointment2(Object p1) {
    return 'الموعد: $p1';
  }

  @override
  String get enteredTheClinicNow => '🚪 دخل العيادة الآن';

  @override
  String get backToWaiting => '↩️ رجوع للانتظار';

  @override
  String get absentDidNotShowUp => '❌ غائب / لم يحضر';

  @override
  String waiting(Object p1) {
    return '⏳ في الانتظار ($p1)';
  }

  @override
  String done2(Object p1) {
    return '✅ تم الكشف ($p1)';
  }

  @override
  String absentCancelled(Object p1) {
    return '🚫 غائب/ملغى ($p1)';
  }

  @override
  String get payAtTheClinic2 => 'الدفع في العيادة 🟡';

  @override
  String get appointmentPostponedBy10Minutes => 'تم تأجيل الموعد 10 دقائق';

  @override
  String get appointmentMovedEarlier => 'تم تقديم الموعد';

  @override
  String get postponeTheAppointmentBy10 => 'تأجيل الموعد 10 دقائق';

  @override
  String get moveTheAppointmentEarlier => 'تقديم الموعد';

  @override
  String get markAsAbsent => 'تسجيل كغائب';

  @override
  String get noPatientsHaveBeenSeen => 'لا يوجد مرضى تم كشفهم بعد';

  @override
  String get noAbsentPatients => 'لا يوجد مرضى غائبون';

  @override
  String get manualWalkInBooking => 'تسجيل حجز يدوي (Walk-in)';

  @override
  String get searchByPatientName => 'ابحث باسم المريض';

  @override
  String get noPatientRegisteredWithThis => 'لا يوجد مريض مسجل بهذه البيانات';

  @override
  String get recallAPatientSLast => '🔍 استرجاع آخر بيانات مريض';

  @override
  String get basicPatientData => 'بيانات المريض الأساسية';

  @override
  String get name => 'الاسم';

  @override
  String get patientSFullName => 'اسم المريض الثلاثي';

  @override
  String get ageInYears => 'السن بالسنوات';

  @override
  String get male => '👨 ذكر';

  @override
  String get female => '👩 أنثى';

  @override
  String get visitType2 => 'نوع الحضور';

  @override
  String get newVisit => '🆕 كشف جديد';

  @override
  String get followUpConsultation => '🔄 إعادة / استشارة';

  @override
  String get showTestsScans => '🧪 عرض تحاليل / أشعة';

  @override
  String get visitPriceEgp => 'سعر الزيارة (ج.م)';

  @override
  String get enterTheVisitPrice => 'أدخل سعر الزيارة';

  @override
  String get patientSPositionInToday => 'موقع المريض في طابور اليوم';

  @override
  String get expectedTicketNumber => 'رقم التذكرة المتوقع';

  @override
  String get expectedEntryTime => '⏱️ الوقت المتوقع للدخول';

  @override
  String get emergencyEntryPriority => 'حالة طارئة / أولوية دخول ⚠️';

  @override
  String get thePatientMovesUpIn =>
      'يتقدم المريض في الطابور ويتحدث رقم التذكرة';

  @override
  String get cancelAndReset => '✖ إلغاء وإعادة تعيين';

  @override
  String get resetDone => 'تم إعادة التعيين';

  @override
  String confirmBookingAndIssueTicket(Object p1) {
    return '✅ تأكيد الحجز وإصدار التذكرة (#$p1)';
  }

  @override
  String get bookedAndTicketIssued => 'تم الحجز وإصدار التذكرة';

  @override
  String get ticketNumber => 'رقم التذكرة';

  @override
  String expectedEntry(Object p1, Object p2) {
    return 'الدخول المتوقع ~$p1$p2';
  }

  @override
  String get bookAnotherPatient => '➕ حجز مريض آخر';

  @override
  String get now => 'الآن';

  @override
  String minutesAgo(Object p1) {
    return 'منذ $p1 دقيقة';
  }

  @override
  String hoursAgo(Object p1) {
    return 'منذ $p1 ساعة';
  }

  @override
  String get yesterday => 'أمس';

  @override
  String daysAgo(Object p1) {
    return 'منذ $p1 يوم';
  }

  @override
  String get fileSizeIsLargerThan => 'حجم الملف أكبر من 5 ميجابايت';

  @override
  String get imageSizeIsLargerThan => 'حجم الصورة أكبر من 5 ميجابايت';

  @override
  String get couldNotPickTheImage => 'تعذّر اختيار الصورة';

  @override
  String get couldNotPickTheFile => 'تعذّر اختيار الملف';

  @override
  String get couldNotLoadTheNotifications => 'تعذّر تحميل التنبيهات';

  @override
  String get allNotificationsMarkedAsRead => 'تم تحديد كل التنبيهات كمقروءة';

  @override
  String get actionDone => 'تم تنفيذ الإجراء';

  @override
  String get offerDeclined => 'تم رفض العرض';

  @override
  String get offerDeclinedAndPassedTo => 'تم رفض العرض وتحويله للي بعده';

  @override
  String get thisAccountIsNotAuthorized =>
      'هذا الحساب غير مصرّح له بدخول لوحة الأدمن.';

  @override
  String get couldNotSignInPlease => 'تعذّر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get checkYourInternetConnectionAnd =>
      'تحقق من الاتصال بالإنترنت وحاول مرة أخرى.';

  @override
  String get tooManyAttemptsWaitA =>
      'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get enterAValidEmailAddress => 'اكتب بريدًا إلكترونيًا صحيحًا.';

  @override
  String get theEmailOrPasswordIs =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get couldNotVerifyAdminPermission =>
      'تعذّر التحقق من صلاحية الأدمن. حاول مرة أخرى.';

  @override
  String get signOutDidNotComplete =>
      'لم يكتمل تسجيل الخروج، والحساب ما زال مسجّلًا على هذا المتصفح. اضغط «إعادة محاولة تسجيل الخروج».';

  @override
  String get couldNotLoadTheRequests2 => 'تعذّر تحميل الطلبات. حاول مرة أخرى.';

  @override
  String get theDoctorWasApproved => 'تمت الموافقة على الدكتور.';

  @override
  String get approvalFailedPleaseTryAgain => 'لم تتم الموافقة. حاول مرة أخرى.';

  @override
  String get theRejectionReasonMustBe =>
      'يجب أن يكون سبب الرفض أقل من 300 حرف.';

  @override
  String get theRequestWasRejectedAnd => 'تم رفض الطلب وحفظ السبب.';

  @override
  String get rejectionFailedPleaseTryAgain => 'لم يتم الرفض. حاول مرة أخرى.';

  @override
  String get theSuspensionReasonMustBe =>
      'يجب أن يكون سبب الإيقاف أقل من 300 حرف.';

  @override
  String get theDoctorAccountWasSuspended => 'تم إيقاف حساب الدكتور.';

  @override
  String get suspensionFailedPleaseTryAgain => 'لم يتم الإيقاف. حاول مرة أخرى.';

  @override
  String get theDoctorWasReactivated => 'تمت إعادة تفعيل الدكتور.';

  @override
  String get adminSignIn => 'تسجيل دخول الأدمن';

  @override
  String get enterTheEmailAndPassword => 'اكتب البريد وكلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get retrySignOut => 'إعادة محاولة تسجيل الخروج';

  @override
  String get registrationNumber => 'رقم القيد';

  @override
  String get syndicateCard2 => 'كارنيه النقابة';

  @override
  String get suspensionReason => 'سبب الإيقاف';

  @override
  String get rejectionReason => 'سبب الرفض';

  @override
  String get suspensionReasonRequired => 'سبب الإيقاف (مطلوب)';

  @override
  String get rejectionReasonRequired => 'سبب الرفض (مطلوب)';

  @override
  String get writeTheReasonForSuspending =>
      'اكتب سبب إيقاف الحساب، وسيظهر للدكتور';

  @override
  String get writeWhatTheDoctorNeeds => 'اكتب ما يحتاج الدكتور إلى تصحيحه';

  @override
  String get pleaseWriteTheReasonFirst => 'يُرجى كتابة السبب أولًا.';

  @override
  String get confirmSuspension => 'تأكيد الإيقاف';

  @override
  String get confirmRejection => 'تأكيد الرفض';

  @override
  String get suspendAccount => 'إيقاف الحساب';

  @override
  String get reactivate => 'إعادة التفعيل';

  @override
  String get reject => 'رفض';

  @override
  String get approveAfterReview => 'الموافقة بعد المراجعة';

  @override
  String get approve => 'موافقة';

  @override
  String get notProvided => 'غير مذكور';

  @override
  String get noCardImageToShow => 'لا توجد صورة كارنيه لعرضها';

  @override
  String get couldNotShowTheCard => 'تعذّر عرض صورة الكارنيه';

  @override
  String get loadingTheImage => 'جارٍ تحميل الصورة...';

  @override
  String get tapToZoom => 'اضغط للتكبير';

  @override
  String get couldNotShowTheImage => 'تعذّر عرض الصورة';

  @override
  String get underReview => 'قيد المراجعة';

  @override
  String get approved => 'المقبولون';

  @override
  String get suspended => 'الموقوفون';

  @override
  String get rejected => 'المرفوضون';

  @override
  String get doctorRequests => 'طلبات الأطباء';

  @override
  String get couldNotLoadTheRequests3 => 'تعذّر تحميل الطلبات.';

  @override
  String get searchByNameEmailOr =>
      'ابحث بالاسم أو البريد الإلكتروني أو التخصص';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get filterBySpecialty => 'تصفية حسب التخصص';

  @override
  String get clearFilter => 'مسح التصفية';

  @override
  String results(Object p1) {
    return '$p1 نتيجة';
  }

  @override
  String get noRequestsUnderReview => 'لا توجد طلبات قيد المراجعة.';

  @override
  String get noApprovedDoctorsYet => 'لا يوجد أطباء مقبولون بعد.';

  @override
  String get noSuspendedDoctors => 'لا يوجد أطباء موقوفون.';

  @override
  String get noRejectedRequests => 'لا توجد طلبات مرفوضة.';

  @override
  String get noResultsMatchTheSearch => 'لا توجد نتائج مطابقة للبحث.';

  @override
  String get specialtyNotProvided => 'التخصص غير مذكور';

  @override
  String get approved2 => 'مقبول';

  @override
  String get rejected2 => 'مرفوض';

  @override
  String get suspended2 => 'موقوف';

  @override
  String get all => 'الكل';

  @override
  String get appointments => 'المواعيد';

  @override
  String get paymobPayments => 'مدفوعات Paymob';

  @override
  String get arrivals => 'الوصول';

  @override
  String get clinicAndAssistantNotifications => 'تنبيهات العيادة والمساعد';

  @override
  String youHaveNewNotifications(Object p1) {
    return 'لديك $p1 تنبيهات جديدة';
  }

  @override
  String get noNewNotifications => 'لا توجد تنبيهات جديدة';

  @override
  String get markAllAsRead => 'تحديد الكل كمقروء';

  @override
  String get noNotificationsHere => 'لا توجد تنبيهات هنا';

  @override
  String get weWillTellYouAs => 'سنخبرك فور وصول أي جديد.';

  @override
  String get doctorNotifications => 'تنبيهات الطبيب';

  @override
  String get noNotificationsRightNow => 'لا توجد تنبيهات حاليًا';

  @override
  String get alertsAndNotifications => 'التنبيهات والإشعارات';

  @override
  String unreadNotifications(Object p1) {
    return '$p1 تنبيهات غير مقروءة';
  }

  @override
  String get waitlist => 'قائمة الانتظار';

  @override
  String get ePrescription => 'الروشتة الإلكترونية';

  @override
  String get thePrescriptionIsNotAvailable =>
      'الروشتة لسه مش متاحة على جهازك. اتأكد إن النت شغال واضغط إعادة المحاولة.';

  @override
  String get noMedicinesWereAdded => 'لم تتم إضافة أدوية.';

  @override
  String get ePrescription2 => 'روشتة إلكترونية';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String reviews(Object p1, Object p2) {
    return '⭐ $p1 ($p2 تقييم)';
  }

  @override
  String waitMinutes(Object p1) {
    return '🕒 انتظار $p1 دقيقة';
  }

  @override
  String get done3 => 'تمت الخدمة ✅';

  @override
  String get insideNow => 'بالداخل الآن 🩺';

  @override
  String get nextPatient2 => 'المريض التالي ⏳';

  @override
  String get absent => 'غائب';

  @override
  String get waiting2 => 'في الانتظار';

  @override
  String get you => 'أنت';

  @override
  String get sentOn => 'تم الإرسال';

  @override
  String get prioritySuffix => ' · أولوية ⚠️';
}
