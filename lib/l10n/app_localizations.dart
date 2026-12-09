import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'طبيبك'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @emptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بيانات'**
  String get emptyTitle;

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما'**
  String get errorTitle;

  /// No description provided for @authSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حسابك من الإدارة.'**
  String get authSuspended;

  /// No description provided for @authRejected.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلب انضمامك.'**
  String get authRejected;

  /// No description provided for @authReasonLine.
  ///
  /// In ar, this message translates to:
  /// **'{head}\nالسبب: {reason}'**
  String authReasonLine(String head, String reason);

  /// No description provided for @errUserNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب بهذا البريد الإلكتروني'**
  String get errUserNotFound;

  /// No description provided for @errWrongCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة'**
  String get errWrongCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد الإلكتروني مسجل بالفعل'**
  String get errEmailInUse;

  /// No description provided for @errDifferentCredential.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجل بطريقة دخول أخرى'**
  String get errDifferentCredential;

  /// No description provided for @errWeakPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور ضعيفة'**
  String get errWeakPassword;

  /// No description provided for @errInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني غير صحيح'**
  String get errInvalidEmail;

  /// No description provided for @errUserDisabled.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف هذا الحساب'**
  String get errUserDisabled;

  /// No description provided for @errOperationNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدخول هذه غير مفعّلة حالياً'**
  String get errOperationNotAllowed;

  /// No description provided for @errNoInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get errNoInternet;

  /// No description provided for @errTooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'تم إجراء محاولات عديدة، يُرجى الانتظار قليلًا'**
  String get errTooManyRequests;

  /// No description provided for @errGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ، يُرجى المحاولة مرة أخرى'**
  String get errGeneric;

  /// No description provided for @errLoginFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول'**
  String get errLoginFailed;

  /// No description provided for @errRegistrationIncomplete.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل هذا الحساب لم يكتمل. تواصل مع فريق التطبيق لمراجعة الحساب.'**
  String get errRegistrationIncomplete;

  /// No description provided for @errNoAccountForEmail.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مسجل بهذا البريد. يُرجى إنشاء حساب جديد أولاً'**
  String get errNoAccountForEmail;

  /// No description provided for @errPendingReview.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال حسابك قيد المراجعة من الإدارة.'**
  String get errPendingReview;

  /// No description provided for @errGoogleLogin.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تسجيل الدخول بجوجل، حاول مرة أخرى'**
  String get errGoogleLogin;

  /// No description provided for @errFacebookLoginFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول بفيسبوك، حاول مرة أخرى'**
  String get errFacebookLoginFailed;

  /// No description provided for @errNoAccountForSocial.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مسجل بهذا الحساب. يُرجى إنشاء حساب جديد أولاً'**
  String get errNoAccountForSocial;

  /// No description provided for @errFacebookLogin.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تسجيل الدخول بفيسبوك، حاول مرة أخرى'**
  String get errFacebookLogin;

  /// No description provided for @errCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إنشاء الحساب'**
  String get errCreateAccount;

  /// No description provided for @errUploadSyndicateCard.
  ///
  /// In ar, this message translates to:
  /// **'يُرجى رفع بطاقة النقابة'**
  String get errUploadSyndicateCard;

  /// No description provided for @errInviteLinkOrEmailUsed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر ربط حسابك بالدعوة، أو البريد الإلكتروني مستخدم بحساب آخر'**
  String get errInviteLinkOrEmailUsed;

  /// No description provided for @errEmailUsedByOther.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد الإلكتروني مستخدم بحساب آخر'**
  String get errEmailUsedByOther;

  /// No description provided for @errRegister.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء التسجيل، يُرجى المحاولة مرة أخرى'**
  String get errRegister;

  /// No description provided for @errAccountExistsLogin.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مسجل بالفعل. يُرجى تسجيل الدخول'**
  String get errAccountExistsLogin;

  /// No description provided for @errGoogleConnect.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء الاتصال بحساب Google'**
  String get errGoogleConnect;

  /// No description provided for @errFacebookConnect.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء الاتصال بحساب فيسبوك'**
  String get errFacebookConnect;

  /// No description provided for @errGoogleSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة Google، يُرجى المحاولة مرة أخرى'**
  String get errGoogleSessionExpired;

  /// No description provided for @errRegisterSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة التسجيل، يُرجى البدء من جديد'**
  String get errRegisterSessionExpired;

  /// No description provided for @errAccountExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب مسجل بالفعل'**
  String get errAccountExists;

  /// No description provided for @errCompleteRegistration.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء إكمال التسجيل، يُرجى المحاولة مرة أخرى'**
  String get errCompleteRegistration;

  /// No description provided for @errCreatedButFailedSocial.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس طريقة الدخول.'**
  String get errCreatedButFailedSocial;

  /// No description provided for @errCreatedButFailedEmail.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب لكن حدث خطأ بعد الحفظ. جرّب تسجيل الدخول بنفس البريد الإلكتروني.'**
  String get errCreatedButFailedEmail;

  /// No description provided for @errCleanupFailed.
  ///
  /// In ar, this message translates to:
  /// **'{baseMessage}\nتعذر إلغاء التسجيل الناقص تلقائيًا. تواصل مع فريق التطبيق لمراجعة الحساب.'**
  String errCleanupFailed(String baseMessage);

  /// No description provided for @errNotInvited.
  ///
  /// In ar, this message translates to:
  /// **'الإيميل ده مش مدعو من دكتور. اطلب من الدكتور يبعتلك دعوة على نفس الإيميل الأول.'**
  String get errNotInvited;

  /// No description provided for @errLogoutFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الخروج. تأكد من الاتصال وحاول مرة أخرى.'**
  String get errLogoutFailed;

  /// No description provided for @errLogoutLocalWipeFailed.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الخروج لكن تعذر مسح بيانات الجلسة من الجهاز.'**
  String get errLogoutLocalWipeFailed;

  /// No description provided for @pickAccountTypeFirst.
  ///
  /// In ar, this message translates to:
  /// **'يُرجى اختيار نوع الحساب أولًا'**
  String get pickAccountTypeFirst;

  /// No description provided for @accountTypeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف ستستخدم طبيبك؟'**
  String get accountTypeTitle;

  /// No description provided for @accountTypeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع حسابك للبدء.'**
  String get accountTypeSubtitle;

  /// No description provided for @rolePatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض'**
  String get rolePatient;

  /// No description provided for @rolePatientDesc.
  ///
  /// In ar, this message translates to:
  /// **'أدِر سجلّك الصحي، واحجز المواعيد، وتواصل مع فريقك الطبي.'**
  String get rolePatientDesc;

  /// No description provided for @roleDoctor.
  ///
  /// In ar, this message translates to:
  /// **'طبيب'**
  String get roleDoctor;

  /// No description provided for @roleDoctorDesc.
  ///
  /// In ar, this message translates to:
  /// **'اطّلع على ملفات المرضى، وأدِر المواعيد، ونسّق الرعاية داخل الشبكة.'**
  String get roleDoctorDesc;

  /// No description provided for @roleAssistant.
  ///
  /// In ar, this message translates to:
  /// **'مساعد'**
  String get roleAssistant;

  /// No description provided for @roleAssistantDesc.
  ///
  /// In ar, this message translates to:
  /// **'أدِر قائمة انتظار العيادة، واستقبل الحجوزات المباشرة، ونظّم جدول الطبيب اليومي.'**
  String get roleAssistantDesc;

  /// No description provided for @linkResent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرابط مرة أخرى'**
  String get linkResent;

  /// No description provided for @checkEmailTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من بريدك الإلكتروني'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailSentTo.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رابط إعادة تعيين كلمة المرور إلى\n{email}'**
  String checkEmailSentTo(String email);

  /// No description provided for @checkEmailInstructions.
  ///
  /// In ar, this message translates to:
  /// **'افتح الرابط، وأدخل كلمة المرور الجديدة، ثم عد وسجّل الدخول.\nوتحقق أيضًا من مجلد الرسائل غير المرغوب فيها.'**
  String get checkEmailInstructions;

  /// No description provided for @resendLink.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرابط'**
  String get resendLink;

  /// No description provided for @resendAfter.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {seconds} ث'**
  String resendAfter(int seconds);

  /// No description provided for @backToLogin.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى تسجيل الدخول'**
  String get backToLogin;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordDesc.
  ///
  /// In ar, this message translates to:
  /// **'لا داعي للقلق. أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل إليك رابطًا لإعادة تعيين كلمة المرور.'**
  String get forgotPasswordDesc;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الإلكتروني'**
  String get emailHint;

  /// No description provided for @sendLink.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get sendLink;

  /// No description provided for @rememberedPassword.
  ///
  /// In ar, this message translates to:
  /// **'تذكرت كلمة المرور؟ '**
  String get rememberedPassword;

  /// No description provided for @rememberMeRequired.
  ///
  /// In ar, this message translates to:
  /// **'لازم تعلّم على «تذكرني» الأول عشان تقدر تدخل'**
  String get rememberMeRequired;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get passwordHint;

  /// No description provided for @accountUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'لا يزال حسابك قيد المراجعة'**
  String get accountUnderReview;

  /// No description provided for @orContinueWith.
  ///
  /// In ar, this message translates to:
  /// **'أو تابع باستخدام'**
  String get orContinueWith;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get noAccount;

  /// No description provided for @createAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccount;

  /// No description provided for @rememberMe.
  ///
  /// In ar, this message translates to:
  /// **'تذكرني'**
  String get rememberMe;

  /// No description provided for @requestSentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلبك'**
  String get requestSentTitle;

  /// No description provided for @requestSentBody.
  ///
  /// In ar, this message translates to:
  /// **'سنراجع بياناتك وبطاقة النقابة، وسيُفعَّل حسابك خلال 24 ساعة.'**
  String get requestSentBody;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @username.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم'**
  String get usernameHint;

  /// No description provided for @age.
  ///
  /// In ar, this message translates to:
  /// **'العمر'**
  String get age;

  /// No description provided for @ageHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل العمر'**
  String get ageHint;

  /// No description provided for @ageInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عمرًا صحيحًا'**
  String get ageInvalid;

  /// No description provided for @gender.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get gender;

  /// No description provided for @genderHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر النوع'**
  String get genderHint;

  /// No description provided for @genderRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار النوع'**
  String get genderRequired;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPassword;

  /// No description provided for @confirmPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'أعد إدخال كلمة المرور'**
  String get confirmPasswordHint;

  /// No description provided for @passwordsMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get passwordsMismatch;

  /// No description provided for @assistantInviteOnly.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل كمساعد بالدعوة فقط: استخدم نفس البريد الإلكتروني الذي أرسل له الطبيب الدعوة.'**
  String get assistantInviteOnly;

  /// No description provided for @haveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get haveAccount;

  /// No description provided for @professionalInfo.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المهنية'**
  String get professionalInfo;

  /// No description provided for @specialty.
  ///
  /// In ar, this message translates to:
  /// **'التخصص'**
  String get specialty;

  /// No description provided for @specialtyHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر التخصص'**
  String get specialtyHint;

  /// No description provided for @specialtyRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار التخصص'**
  String get specialtyRequired;

  /// No description provided for @degree.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة العلمية'**
  String get degree;

  /// No description provided for @degreeHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدرجة العلمية'**
  String get degreeHint;

  /// No description provided for @degreeRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى اختيار الدرجة العلمية'**
  String get degreeRequired;

  /// No description provided for @licenseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم ترخيص النقابة'**
  String get licenseNumber;

  /// No description provided for @licenseNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 129845'**
  String get licenseNumberHint;

  /// No description provided for @experienceYears.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get experienceYears;

  /// No description provided for @experienceYearsHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل عدد السنوات'**
  String get experienceYearsHint;

  /// No description provided for @doctorReviewNote.
  ///
  /// In ar, this message translates to:
  /// **'تُراجع حسابات الأطباء قبل التفعيل. نتحقق من رقم الترخيص وبطاقة النقابة، وعادةً يستغرق ذلك 24 ساعة.'**
  String get doctorReviewNote;

  /// No description provided for @syndicateCard.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة النقابة'**
  String get syndicateCard;

  /// No description provided for @noFileSelected.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم اختيار ملف (صورة أو PDF، بحد أقصى 5 ميجابايت)'**
  String get noFileSelected;

  /// No description provided for @upload.
  ///
  /// In ar, this message translates to:
  /// **'رفع'**
  String get upload;

  /// No description provided for @syndicateCardRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى رفع بطاقة النقابة'**
  String get syndicateCardRequired;

  /// No description provided for @iAgreeTo.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على '**
  String get iAgreeTo;

  /// No description provided for @termsAndConditions.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsAndConditions;

  /// No description provided for @termsRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى الموافقة على الشروط والأحكام'**
  String get termsRequired;

  /// No description provided for @sessionCheckFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من الجلسة حاليًا'**
  String get sessionCheckFailed;

  /// No description provided for @terms1Title.
  ///
  /// In ar, this message translates to:
  /// **'1. تسجيل الحساب'**
  String get terms1Title;

  /// No description provided for @terms1Body.
  ///
  /// In ar, this message translates to:
  /// **'يجب تقديم معلومات دقيقة وكاملة عند إنشاء الحساب. ويتحمل المستخدم مسؤولية الحفاظ على سرية بيانات حسابه.'**
  String get terms1Body;

  /// No description provided for @terms2Title.
  ///
  /// In ar, this message translates to:
  /// **'2. مسؤوليات المستخدم'**
  String get terms2Title;

  /// No description provided for @terms2Body.
  ///
  /// In ar, this message translates to:
  /// **'يجب استخدام طبيبك بمسؤولية، ويُحظر تقديم معلومات غير صحيحة أو إساءة استخدام التطبيق.'**
  String get terms2Body;

  /// No description provided for @terms3Title.
  ///
  /// In ar, this message translates to:
  /// **'3. إخلاء المسؤولية الطبية'**
  String get terms3Title;

  /// No description provided for @terms3Body.
  ///
  /// In ar, this message translates to:
  /// **'صُمم طبيبك لتسهيل التواصل بين المرضى والعاملين في المجال الصحي. وهو ليس بديلًا عن خدمات الطوارئ الطبية ولا عن الرأي الطبي المتخصص.'**
  String get terms3Body;

  /// No description provided for @terms4Title.
  ///
  /// In ar, this message translates to:
  /// **'4. مسؤوليات الطبيب'**
  String get terms4Title;

  /// No description provided for @terms4Body.
  ///
  /// In ar, this message translates to:
  /// **'يجب على الأطباء تقديم بيانات مهنية دقيقة ووثائق اعتماد سارية. وقد تتطلب حسابات الأطباء التحقق منها قبل التفعيل.'**
  String get terms4Body;

  /// No description provided for @terms5Title.
  ///
  /// In ar, this message translates to:
  /// **'5. الموافقة على الحساب'**
  String get terms5Title;

  /// No description provided for @terms5Body.
  ///
  /// In ar, this message translates to:
  /// **'قد تتطلب بعض الحسابات مراجعة إدارية قبل إتاحة جميع ميزات التطبيق.'**
  String get terms5Body;

  /// No description provided for @terms6Title.
  ///
  /// In ar, this message translates to:
  /// **'6. تعليق الحساب'**
  String get terms6Title;

  /// No description provided for @terms6Body.
  ///
  /// In ar, this message translates to:
  /// **'يحتفظ طبيبك بالحق في تقييد أو تعليق الحسابات المخالفة لهذه الشروط.'**
  String get terms6Body;

  /// No description provided for @terms7Title.
  ///
  /// In ar, this message translates to:
  /// **'7. تعديل الشروط'**
  String get terms7Title;

  /// No description provided for @terms7Body.
  ///
  /// In ar, this message translates to:
  /// **'قد نحدّث هذه الشروط عند الحاجة. ويُعد استمرار استخدام التطبيق موافقة على الشروط المحدّثة.'**
  String get terms7Body;

  /// No description provided for @termsReadCarefully.
  ///
  /// In ar, this message translates to:
  /// **'يرجى القراءة بعناية'**
  String get termsReadCarefully;

  /// No description provided for @termsIntro.
  ///
  /// In ar, this message translates to:
  /// **'توضح الشروط التالية قواعد استخدام طبيبك.'**
  String get termsIntro;

  /// No description provided for @termsGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليلك لاستخدام طبيبك بأمان ومسؤولية.'**
  String get termsGuide;

  /// No description provided for @termsWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا بك في طبيبك! بإنشاء حساب أو باستخدام التطبيق، فإنك توافق على الالتزام بهذه الشروط والأحكام.'**
  String get termsWelcome;

  /// No description provided for @termsAcknowledge.
  ///
  /// In ar, this message translates to:
  /// **'باستخدامك طبيبك، فإنك تقر بأنك قرأت هذه الشروط والأحكام ووافقت عليها.'**
  String get termsAcknowledge;

  /// No description provided for @backToSignup.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى إنشاء الحساب'**
  String get backToSignup;

  /// No description provided for @errLocalWipeRetry.
  ///
  /// In ar, this message translates to:
  /// **'تعذر مسح بيانات الجلسة من الجهاز، حاول مرة أخرى.'**
  String get errLocalWipeRetry;

  /// No description provided for @errSignOutRetry.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الخروج من الحساب، حاول مرة أخرى.'**
  String get errSignOutRetry;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @passwordMinLength.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور {min} أحرف على الأقل'**
  String passwordMinLength(int min);

  /// No description provided for @invalidPhone10.
  ///
  /// In ar, this message translates to:
  /// **'رقم غير صحيح (10 أرقام تبدأ بـ 1)'**
  String get invalidPhone10;

  /// No description provided for @nationalId14.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي 14 رقماً'**
  String get nationalId14;

  /// No description provided for @enterFullName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الأول والأخير على الأقل'**
  String get enterFullName;

  /// No description provided for @enterValidAge.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سناً صحيحاً'**
  String get enterValidAge;

  /// No description provided for @enterCode6.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المكوّن من 6 أرقام'**
  String get enterCode6;

  /// No description provided for @enterValidPrice.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعراً صحيحاً'**
  String get enterValidPrice;

  /// No description provided for @enterValidNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا'**
  String get enterValidNumber;

  /// No description provided for @enterLicense.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك أدخل رقم الترخيص'**
  String get enterLicense;

  /// No description provided for @enterValidLicense.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم ترخيص صحيح'**
  String get enterValidLicense;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
