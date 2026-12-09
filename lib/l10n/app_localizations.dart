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

  /// No description provided for @chooseASuitableDay.
  ///
  /// In ar, this message translates to:
  /// **'اختر اليوم المناسب'**
  String get chooseASuitableDay;

  /// No description provided for @visitType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الكشف'**
  String get visitType;

  /// No description provided for @theClinicIsTemporarilyClosed.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مقفولة مؤقتًا، الحجز هيفتح لما الدكتور يفتحها تاني'**
  String get theClinicIsTemporarilyClosed;

  /// No description provided for @bookANewAppointment.
  ///
  /// In ar, this message translates to:
  /// **'حجز موعد جديد'**
  String get bookANewAppointment;

  /// No description provided for @noAppointmentsAvailableToBook.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواعيد متاحة للحجز'**
  String get noAppointmentsAvailableToBook;

  /// No description provided for @theDoctorHasNotPublished.
  ///
  /// In ar, this message translates to:
  /// **'الدكتور لسه منشرش جدول مواعيده. جرّب تاني بعدين.'**
  String get theDoctorHasNotPublished;

  /// No description provided for @availableTimes.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد المتاحة'**
  String get availableTimes;

  /// No description provided for @noTimesAvailableOnThis.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواعيد متاحة في اليوم ده'**
  String get noTimesAvailableOnThis;

  /// No description provided for @pickAnotherDayOrCheck.
  ///
  /// In ar, this message translates to:
  /// **'اختار يوم تاني أو راجع جدول الدكتور.'**
  String get pickAnotherDayOrCheck;

  /// No description provided for @available.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get available;

  /// No description provided for @selected.
  ///
  /// In ar, this message translates to:
  /// **'محدد'**
  String get selected;

  /// No description provided for @booked.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get booked;

  /// No description provided for @clinicTemporarilyClosed.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مقفولة مؤقتًا'**
  String get clinicTemporarilyClosed;

  /// No description provided for @theDoctorHasTemporarilyClosed.
  ///
  /// In ar, this message translates to:
  /// **'الدكتور قافل الحجز مؤقتًا، فمش متاح حجز جديد ولا انضمام لقائمة الانتظار دلوقتي. مواعيدك المؤكدة زي ما هي، وقائمة الانتظار الحالية مش بتتأثر.'**
  String get theDoctorHasTemporarilyClosed;

  /// No description provided for @isTheTimeYouWant.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المطلوب مكتمل؟ انضم لقائمة الانتظار الذكية'**
  String get isTheTimeYouWant;

  /// No description provided for @weWillSendYouAn.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل لك إشعاراً فورياً بمجرد إلغاء أي مريض لحجزه، لتأكيد دخولك تلقائياً.'**
  String get weWillSendYouAn;

  /// No description provided for @youJoinedTheSmartWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'تم الانضمام لقائمة الانتظار الذكية وحفظها في مواعيدي'**
  String get youJoinedTheSmartWaitlist;

  /// No description provided for @joinTheSmartWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'الانضمام لقائمة الانتظار الذكية'**
  String get joinTheSmartWaitlist;

  /// No description provided for @clinicVisit.
  ///
  /// In ar, this message translates to:
  /// **'كشف في العيادة'**
  String get clinicVisit;

  /// No description provided for @payOnline.
  ///
  /// In ar, this message translates to:
  /// **'الدفع أونلاين'**
  String get payOnline;

  /// No description provided for @payAtTheClinic.
  ///
  /// In ar, this message translates to:
  /// **'الدفع في العيادة'**
  String get payAtTheClinic;

  /// No description provided for @selectedTime.
  ///
  /// In ar, this message translates to:
  /// **'الموعد المحدد'**
  String get selectedTime;

  /// No description provided for @notSelectedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم التحديد بعد'**
  String get notSelectedYet;

  /// No description provided for @total.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get total;

  /// No description provided for @egp.
  ///
  /// In ar, this message translates to:
  /// **'{p1} ج.م'**
  String egp(Object p1);

  /// No description provided for @theBookingRequestWasSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الحجز للعيادة، وهيوصلك إشعار بالتأكيد'**
  String get theBookingRequestWasSent;

  /// No description provided for @thisTimeHasPassedChoose.
  ///
  /// In ar, this message translates to:
  /// **'المعاد ده عدّى، اختر موعداً تاني'**
  String get thisTimeHasPassedChoose;

  /// No description provided for @chooseATimeToContinue.
  ///
  /// In ar, this message translates to:
  /// **'اختر موعداً للمتابعة'**
  String get chooseATimeToContinue;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBooking;

  /// No description provided for @confirmBookingAndGoTo.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز والإحالة للدفع'**
  String get confirmBookingAndGoTo;

  /// No description provided for @viewMyAppointments.
  ///
  /// In ar, this message translates to:
  /// **'عرض مواعيدي'**
  String get viewMyAppointments;

  /// No description provided for @anErrorOccurred.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ'**
  String get anErrorOccurred;

  /// No description provided for @doctorProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي للطبيب'**
  String get doctorProfile;

  /// No description provided for @consultationFee.
  ///
  /// In ar, this message translates to:
  /// **'سعر الكشف'**
  String get consultationFee;

  /// No description provided for @arriveBeforeTheAppointment.
  ///
  /// In ar, this message translates to:
  /// **'الحضور قبل الموعد'**
  String get arriveBeforeTheAppointment;

  /// No description provided for @s15Minutes.
  ///
  /// In ar, this message translates to:
  /// **'15 دقيقة'**
  String get s15Minutes;

  /// No description provided for @experience.
  ///
  /// In ar, this message translates to:
  /// **'الخبرة'**
  String get experience;

  /// No description provided for @years.
  ///
  /// In ar, this message translates to:
  /// **'+{p1} سنة'**
  String years(Object p1);

  /// No description provided for @patients.
  ///
  /// In ar, this message translates to:
  /// **'المرضى'**
  String get patients;

  /// No description provided for @patients2.
  ///
  /// In ar, this message translates to:
  /// **'+{p1} مريض'**
  String patients2(Object p1);

  /// No description provided for @aboutTheDoctor.
  ///
  /// In ar, this message translates to:
  /// **'عن الطبيب'**
  String get aboutTheDoctor;

  /// No description provided for @addressAndClinic.
  ///
  /// In ar, this message translates to:
  /// **'العنوان والعيادة'**
  String get addressAndClinic;

  /// No description provided for @doctorBio.
  ///
  /// In ar, this message translates to:
  /// **'نبذة عن الطبيب'**
  String get doctorBio;

  /// No description provided for @servicesOffered.
  ///
  /// In ar, this message translates to:
  /// **'الخدمات المقدمة'**
  String get servicesOffered;

  /// No description provided for @clinicAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان العيادة'**
  String get clinicAddress;

  /// No description provided for @workingHours.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد العمل'**
  String get workingHours;

  /// No description provided for @visit.
  ///
  /// In ar, this message translates to:
  /// **' / كشف'**
  String get visit;

  /// No description provided for @bookAVisitNow.
  ///
  /// In ar, this message translates to:
  /// **'📅 احجز كشف الآن'**
  String get bookAVisitNow;

  /// No description provided for @governorate.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get governorate;

  /// No description provided for @allGovernorates.
  ///
  /// In ar, this message translates to:
  /// **'كل المحافظات'**
  String get allGovernorates;

  /// No description provided for @allSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'كل التخصصات'**
  String get allSpecialties;

  /// No description provided for @doctorsAndClinicsDirectory.
  ///
  /// In ar, this message translates to:
  /// **'دليل الأطباء والعيادات'**
  String get doctorsAndClinicsDirectory;

  /// No description provided for @anUnexpectedErrorOccurred.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get anUnexpectedErrorOccurred;

  /// No description provided for @foundDoctors.
  ///
  /// In ar, this message translates to:
  /// **'تم العثور على {p1} طبيب'**
  String foundDoctors(Object p1);

  /// No description provided for @searchByDoctorHospitalOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الطبيب، المستشفى، أو المنطقة...'**
  String get searchByDoctorHospitalOr;

  /// No description provided for @expectedWaitMinutes.
  ///
  /// In ar, this message translates to:
  /// **'وقت الانتظار المتوقع: {p1} دقيقة'**
  String expectedWaitMinutes(Object p1);

  /// No description provided for @nearYou.
  ///
  /// In ar, this message translates to:
  /// **'(قريب منك)'**
  String get nearYou;

  /// No description provided for @km.
  ///
  /// In ar, this message translates to:
  /// **'({p1} كم)'**
  String km(Object p1);

  /// No description provided for @feeEgp.
  ///
  /// In ar, this message translates to:
  /// **'الكشف: {p1} ج.م'**
  String feeEgp(Object p1);

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get details;

  /// No description provided for @bookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز الآن'**
  String get bookNow;

  /// No description provided for @noMatchingResultsTryChanging.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة، جرّب تعديل الفلاتر'**
  String get noMatchingResultsTryChanging;

  /// No description provided for @couldNotDisplayTheFile.
  ///
  /// In ar, this message translates to:
  /// **'تعذر عرض الملف'**
  String get couldNotDisplayTheFile;

  /// No description provided for @illustrativeDocumentPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة توضيحية للمستند'**
  String get illustrativeDocumentPreview;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @liveUpdate.
  ///
  /// In ar, this message translates to:
  /// **'تحديث مباشر'**
  String get liveUpdate;

  /// No description provided for @yourNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم دورك'**
  String get yourNumber;

  /// No description provided for @nowServing.
  ///
  /// In ar, this message translates to:
  /// **'الدور الحالي بالداخل: {p1}'**
  String nowServing(Object p1);

  /// No description provided for @waitingRoomOrder.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب الحالات بصالة الانتظار'**
  String get waitingRoomOrder;

  /// No description provided for @upcomingAppointments.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد القادمة'**
  String get upcomingAppointments;

  /// No description provided for @activeWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار النشطة'**
  String get activeWaitlist;

  /// No description provided for @pastCancelledAppointments.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد السابقة / الملغاة'**
  String get pastCancelledAppointments;

  /// No description provided for @upcomingAppointments2.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد القادمة ({p1})'**
  String upcomingAppointments2(Object p1);

  /// No description provided for @activeWaitlist2.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار النشطة ({p1})'**
  String activeWaitlist2(Object p1);

  /// No description provided for @pastCancelledAppointments2.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد السابقة / الملغاة ({p1})'**
  String pastCancelledAppointments2(Object p1);

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد قادمة'**
  String get noUpcomingAppointments;

  /// No description provided for @bookYourFirstVisitWith.
  ///
  /// In ar, this message translates to:
  /// **'احجز كشفك الأول مع أفضل الأطباء بالقرب منك.'**
  String get bookYourFirstVisitWith;

  /// No description provided for @noActiveWaitlists.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قوائم انتظار نشطة'**
  String get noActiveWaitlists;

  /// No description provided for @whenADoctorSTimes.
  ///
  /// In ar, this message translates to:
  /// **'عند امتلاء مواعيد طبيب، انضم لقائمة الانتظار وسنخبرك فور توفر موعد.'**
  String get whenADoctorSTimes;

  /// No description provided for @weWillNotifyYouAs.
  ///
  /// In ar, this message translates to:
  /// **'سنرسل لك إشعاراً فور توفر موعد، ولديك 10 دقائق لتأكيد الحجز قبل انتقاله للمريض التالي.'**
  String get weWillNotifyYouAs;

  /// No description provided for @noPastOrCancelledAppointments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد سابقة أو ملغاة'**
  String get noPastOrCancelledAppointments;

  /// No description provided for @allYourPastAndCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا جميع مواعيدك السابقة والملغاة.'**
  String get allYourPastAndCancelled;

  /// No description provided for @requestedDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ المطلوب'**
  String get requestedDate;

  /// No description provided for @status.
  ///
  /// In ar, this message translates to:
  /// **'الحالة'**
  String get status;

  /// No description provided for @bookAndPayNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز وادفع الآن'**
  String get bookAndPayNow;

  /// No description provided for @leaveTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من قائمة الانتظار'**
  String get leaveTheWaitlist;

  /// No description provided for @noTimeIsAvailableRight.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موعد متاح حاليًا، هنفضل نبلغك أول ما يتاح'**
  String get noTimeIsAvailableRight;

  /// No description provided for @leaveTheWaitlist2.
  ///
  /// In ar, this message translates to:
  /// **'الخروج من قائمة الانتظار؟'**
  String get leaveTheWaitlist2;

  /// No description provided for @youWillLoseYourCurrent.
  ///
  /// In ar, this message translates to:
  /// **'ستفقد ترتيبك الحالي في القائمة.'**
  String get youWillLoseYourCurrent;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @myAppointmentsAndWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'مواعيدي وقائمة الانتظار'**
  String get myAppointmentsAndWaitlist;

  /// No description provided for @cancelAppointment.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد'**
  String get cancelAppointment;

  /// No description provided for @doYouWantToCancel.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء موعدك مع {p1}؟'**
  String doYouWantToCancel(Object p1);

  /// No description provided for @medicalSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات الطبية'**
  String get medicalSpecialties;

  /// No description provided for @topRatedDoctors.
  ///
  /// In ar, this message translates to:
  /// **'أعلى الأطباء تقييماً'**
  String get topRatedDoctors;

  /// No description provided for @noMatchingDoctors.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أطباء مطابقين'**
  String get noMatchingDoctors;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك 👋'**
  String get welcome;

  /// No description provided for @welcome2.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك، {p1} 👋'**
  String welcome2(Object p1);

  /// No description provided for @howAreYouFeelingToday.
  ///
  /// In ar, this message translates to:
  /// **'كيف تشعر اليوم؟'**
  String get howAreYouFeelingToday;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @searchForADoctorSpecialty.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن طبيب، تخصص، أو عيادة...'**
  String get searchForADoctorSpecialty;

  /// No description provided for @filter.
  ///
  /// In ar, this message translates to:
  /// **'تصفية'**
  String get filter;

  /// No description provided for @bookYourVisitOnlineEasily.
  ///
  /// In ar, this message translates to:
  /// **'احجز كشفك أونلاين بسهولة 🩺'**
  String get bookYourVisitOnlineEasily;

  /// No description provided for @moreThan5000DoctorsAcross.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من ٥٠٠٠ طبيب في كل أنحاء مصر'**
  String get moreThan5000DoctorsAcross;

  /// No description provided for @bookYourVisitEasily.
  ///
  /// In ar, this message translates to:
  /// **'احجز كشفك بسهولة 🩺'**
  String get bookYourVisitEasily;

  /// No description provided for @chooseYourDoctorAndTime.
  ///
  /// In ar, this message translates to:
  /// **'اختار دكتورك وموعدك من التطبيق في دقايق'**
  String get chooseYourDoctorAndTime;

  /// No description provided for @trackingYourHealthIsEasier.
  ///
  /// In ar, this message translates to:
  /// **'متابعة صحتك أسهل 🧪'**
  String get trackingYourHealthIsEasier;

  /// No description provided for @keepYourTestsAndScans.
  ///
  /// In ar, this message translates to:
  /// **'احفظ تحاليلك وأشعتك في سجلك الطبي'**
  String get keepYourTestsAndScans;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل ‹'**
  String get viewAll;

  /// No description provided for @str.
  ///
  /// In ar, this message translates to:
  /// **'{p1}، {p2}'**
  String str(Object p1, Object p2);

  /// No description provided for @bookAnAppointment.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعد'**
  String get bookAnAppointment;

  /// No description provided for @medicalRecordAndTests.
  ///
  /// In ar, this message translates to:
  /// **'السجل الطبي والتحاليل'**
  String get medicalRecordAndTests;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @searchForADocument.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مستند...'**
  String get searchForADocument;

  /// No description provided for @savedDocuments.
  ///
  /// In ar, this message translates to:
  /// **'المستندات المحفوظة ({p1})'**
  String savedDocuments(Object p1);

  /// No description provided for @noDocuments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مستندات'**
  String get noDocuments;

  /// No description provided for @deleteTheDocument.
  ///
  /// In ar, this message translates to:
  /// **'حذف المستند؟'**
  String get deleteTheDocument;

  /// No description provided for @willBePermanentlyDeletedFrom.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف «{p1}» نهائياً من سجلك الطبي.'**
  String willBePermanentlyDeletedFrom(Object p1);

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @documentDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المستند'**
  String get documentDeleted;

  /// No description provided for @theFileNoLongerExists.
  ///
  /// In ar, this message translates to:
  /// **'الملف لم يعد موجوداً على الجهاز'**
  String get theFileNoLongerExists;

  /// No description provided for @sharingStopped.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف المشاركة'**
  String get sharingStopped;

  /// No description provided for @documentSharedWith.
  ///
  /// In ar, this message translates to:
  /// **'تمت مشاركة المستند مع {p1}'**
  String documentSharedWith(Object p1);

  /// No description provided for @shareDocument.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة المستند'**
  String get shareDocument;

  /// No description provided for @chooseTheDoctorAllowedTo.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطبيب المصرح له بالاطلاع على الملف.'**
  String get chooseTheDoctorAllowedTo;

  /// No description provided for @noDoctorsAreAvailableTo.
  ///
  /// In ar, this message translates to:
  /// **'مفيش دكاترة متاحين للمشاركة دلوقتي.'**
  String get noDoctorsAreAvailableTo;

  /// No description provided for @stopSharing.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المشاركة'**
  String get stopSharing;

  /// No description provided for @uploadingTheFile.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع الملف...'**
  String get uploadingTheFile;

  /// No description provided for @tapHereToUploadA.
  ///
  /// In ar, this message translates to:
  /// **'اضغط هنا لرفع تحليل أو أشعة جديدة'**
  String get tapHereToUploadA;

  /// No description provided for @supportsPdfPngJpgFiles.
  ///
  /// In ar, this message translates to:
  /// **'يدعم ملفات PDF, PNG, JPG بحجم أقصى 5 ميجابايت'**
  String get supportsPdfPngJpgFiles;

  /// No description provided for @takeAPhotoWithThe.
  ///
  /// In ar, this message translates to:
  /// **'📷 التقاط صورة بالكاميرا'**
  String get takeAPhotoWithThe;

  /// No description provided for @chooseAFileFromThe.
  ///
  /// In ar, this message translates to:
  /// **'📁 اختيار ملف من الجهاز'**
  String get chooseAFileFromThe;

  /// No description provided for @previewDocument.
  ///
  /// In ar, this message translates to:
  /// **'معاينة المستند 👁️'**
  String get previewDocument;

  /// No description provided for @sharedWith.
  ///
  /// In ar, this message translates to:
  /// **'تمت المشاركة مع {p1}'**
  String sharedWith(Object p1);

  /// No description provided for @notSharedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المشاركة بعد'**
  String get notSharedYet;

  /// No description provided for @allYourMedicalFilesAre.
  ///
  /// In ar, this message translates to:
  /// **'جميع ملفاتك الطبية مشفرة ومحمية بالكامل، ولا يمكن لأحد الاطلاع عليها سوى الأطباء المصرح لهم أثناء الكشف'**
  String get allYourMedicalFilesAre;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @myAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيدي'**
  String get myAppointments;

  /// No description provided for @medicalRecord.
  ///
  /// In ar, this message translates to:
  /// **'السجل الطبي'**
  String get medicalRecord;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @yearsOld.
  ///
  /// In ar, this message translates to:
  /// **'{p1} {p2} {p3} ({p4} سنة)'**
  String yearsOld(Object p1, Object p2, Object p3, Object p4);

  /// No description provided for @signedOut.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الخروج'**
  String get signedOut;

  /// No description provided for @anErrorOccurredWhileLoading.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تحميل البيانات'**
  String get anErrorOccurredWhileLoading;

  /// No description provided for @saveOrCancelTheCurrent.
  ///
  /// In ar, this message translates to:
  /// **'احفظ أو ألغِ التعديل الحالي أولاً'**
  String get saveOrCancelTheCurrent;

  /// No description provided for @changesSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التغييرات ✓'**
  String get changesSaved;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @personalInformation.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الشخصية'**
  String get personalInformation;

  /// No description provided for @medicalInformation.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الطبية'**
  String get medicalInformation;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @tabibakVersion100.
  ///
  /// In ar, this message translates to:
  /// **'طبيبك · الإصدار 1.0.0'**
  String get tabibakVersion100;

  /// No description provided for @editProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تعديل صورة الملف الشخصي'**
  String get editProfilePhoto;

  /// No description provided for @takeAPhotoWithThe2.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة بالكاميرا'**
  String get takeAPhotoWithThe2;

  /// No description provided for @chooseFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get chooseFromGallery;

  /// No description provided for @deletePhoto.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصورة'**
  String get deletePhoto;

  /// No description provided for @photoDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الصورة'**
  String get photoDeleted;

  /// No description provided for @editing.
  ///
  /// In ar, this message translates to:
  /// **'جاري التعديل'**
  String get editing;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get mobileNumber;

  /// No description provided for @cannotBeEdited.
  ///
  /// In ar, this message translates to:
  /// **'(غير قابل للتعديل)'**
  String get cannotBeEdited;

  /// No description provided for @dateOfBirth.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get dateOfBirth;

  /// No description provided for @governorateCity.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة / المدينة'**
  String get governorateCity;

  /// No description provided for @bloodType.
  ///
  /// In ar, this message translates to:
  /// **'فصيلة الدم'**
  String get bloodType;

  /// No description provided for @cm.
  ///
  /// In ar, this message translates to:
  /// **'{p1} سم'**
  String cm(Object p1);

  /// No description provided for @height.
  ///
  /// In ar, this message translates to:
  /// **'الطول'**
  String get height;

  /// No description provided for @kg.
  ///
  /// In ar, this message translates to:
  /// **'{p1} كجم'**
  String kg(Object p1);

  /// No description provided for @weight.
  ///
  /// In ar, this message translates to:
  /// **'الوزن'**
  String get weight;

  /// No description provided for @chronicConditions.
  ///
  /// In ar, this message translates to:
  /// **'الأمراض المزمنة'**
  String get chronicConditions;

  /// No description provided for @noChronicConditions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أمراض مزمنة'**
  String get noChronicConditions;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOut;

  /// No description provided for @youWillNeedToSign.
  ///
  /// In ar, this message translates to:
  /// **'هتحتاج تسجّل الدخول تاني عشان تشوف مواعيدك وسجلك الطبي.'**
  String get youWillNeedToSign;

  /// No description provided for @signOut2.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut2;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveChanges;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @heightFrom50To250.
  ///
  /// In ar, this message translates to:
  /// **'الطول من 50 إلى 250 سم'**
  String get heightFrom50To250;

  /// No description provided for @weightFrom2To300.
  ///
  /// In ar, this message translates to:
  /// **'الوزن من 2 إلى 300 كجم'**
  String get weightFrom2To300;

  /// No description provided for @thisConditionIsAlreadyAdded.
  ///
  /// In ar, this message translates to:
  /// **'المرض موجود بالفعل'**
  String get thisConditionIsAlreadyAdded;

  /// No description provided for @completeBloodTypeHeightAnd.
  ///
  /// In ar, this message translates to:
  /// **'كمّل فصيلة الدم والطول والوزن'**
  String get completeBloodTypeHeightAnd;

  /// No description provided for @chooseBloodType.
  ///
  /// In ar, this message translates to:
  /// **'اختار فصيلة الدم'**
  String get chooseBloodType;

  /// No description provided for @cm2.
  ///
  /// In ar, this message translates to:
  /// **'سم'**
  String get cm2;

  /// No description provided for @kg2.
  ///
  /// In ar, this message translates to:
  /// **'كجم'**
  String get kg2;

  /// No description provided for @addAChronicCondition.
  ///
  /// In ar, this message translates to:
  /// **'أضف مرض مزمن'**
  String get addAChronicCondition;

  /// No description provided for @exampleDiabetes.
  ///
  /// In ar, this message translates to:
  /// **'مثال: سكر'**
  String get exampleDiabetes;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @s256BitEncrypted.
  ///
  /// In ar, this message translates to:
  /// **'bit-256 مشفر'**
  String get s256BitEncrypted;

  /// No description provided for @completeSecurePaymentViaPaymob.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الدفع الآمن عبر Paymob'**
  String get completeSecurePaymentViaPaymob;

  /// No description provided for @cancelThePayment.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء عملية الدفع؟'**
  String get cancelThePayment;

  /// No description provided for @yourTimeWillBeHeld.
  ///
  /// In ar, this message translates to:
  /// **'سيتم الاحتفاظ بموعدك لمدة 10 دقائق فقط قبل إتاحته لمريض آخر.'**
  String get yourTimeWillBeHeld;

  /// No description provided for @continuePayment.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الدفع'**
  String get continuePayment;

  /// No description provided for @yesCancel.
  ///
  /// In ar, this message translates to:
  /// **'نعم، إلغاء'**
  String get yesCancel;

  /// No description provided for @at.
  ///
  /// In ar, this message translates to:
  /// **'{p1} - الساعة {p2}'**
  String at(Object p1, Object p2);

  /// No description provided for @consultationFee2.
  ///
  /// In ar, this message translates to:
  /// **'رسم الكشف'**
  String get consultationFee2;

  /// No description provided for @electronicServiceFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم الخدمة الإلكترونية'**
  String get electronicServiceFee;

  /// No description provided for @totalDue.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي المطلوب'**
  String get totalDue;

  /// No description provided for @debitCreditCards.
  ///
  /// In ar, this message translates to:
  /// **'بطاقات الخصم / الائتمان'**
  String get debitCreditCards;

  /// No description provided for @eWallets.
  ///
  /// In ar, this message translates to:
  /// **'المحافظ الإلكترونية'**
  String get eWallets;

  /// No description provided for @allFinancialTransactionsAreFully.
  ///
  /// In ar, this message translates to:
  /// **'جميع المعاملات المالية تتم بأمان تام عبر بوابة Paymob المعتمدة من البنك المركزى المصري'**
  String get allFinancialTransactionsAreFully;

  /// No description provided for @thisIsADemoDesign.
  ///
  /// In ar, this message translates to:
  /// **'هذا نموذج تصميمي تجريبي — لا تُدخل بيانات بطاقة حقيقية.'**
  String get thisIsADemoDesign;

  /// No description provided for @pleaseCheckTheEntriesIn.
  ///
  /// In ar, this message translates to:
  /// **'يرجى التأكد من صحة المدخلات في الحقول المحددة'**
  String get pleaseCheckTheEntriesIn;

  /// No description provided for @payEgpNow.
  ///
  /// In ar, this message translates to:
  /// **'ادفع {p1} ج.م الآن'**
  String payEgpNow(Object p1);

  /// No description provided for @cancelAndReturnToAppointments.
  ///
  /// In ar, this message translates to:
  /// **'✕ إلغاء العملية والعودة للمواعيد'**
  String get cancelAndReturnToAppointments;

  /// No description provided for @embeddedPaymentFormPaymob.
  ///
  /// In ar, this message translates to:
  /// **'نموذج دفع مضمّن (Paymob)'**
  String get embeddedPaymentFormPaymob;

  /// No description provided for @cardholderName.
  ///
  /// In ar, this message translates to:
  /// **'اسم صاحب البطاقة'**
  String get cardholderName;

  /// No description provided for @cardholderNameIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'اسم صاحب البطاقة مطلوب'**
  String get cardholderNameIsRequired;

  /// No description provided for @cardNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم البطاقة'**
  String get cardNumber;

  /// No description provided for @cardNumberIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'رقم البطاقة مطلوب'**
  String get cardNumberIsRequired;

  /// No description provided for @cardNumberMustBe16.
  ///
  /// In ar, this message translates to:
  /// **'رقم البطاقة يجب أن يكون 16 رقماً'**
  String get cardNumberMustBe16;

  /// No description provided for @expiryDateMmYy.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء (MM/YY)'**
  String get expiryDateMmYy;

  /// No description provided for @invalidDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ غير صالح'**
  String get invalidDate;

  /// No description provided for @securityCodeCvv.
  ///
  /// In ar, this message translates to:
  /// **'رمز الأمان CVV'**
  String get securityCodeCvv;

  /// No description provided for @invalidCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز غير صحيح'**
  String get invalidCode;

  /// No description provided for @saveCardDetailsForLater.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بيانات البطاقة للتسهيل لاحقاً'**
  String get saveCardDetailsForLater;

  /// No description provided for @vodafoneCashWalletNumber010.
  ///
  /// In ar, this message translates to:
  /// **'رقم محفظة فودافون كاش (010)'**
  String get vodafoneCashWalletNumber010;

  /// No description provided for @instapayAddressOrNumberIpa.
  ///
  /// In ar, this message translates to:
  /// **'عنوان أو رقم إنستا باي (IPA)'**
  String get instapayAddressOrNumberIpa;

  /// No description provided for @orangeCashWalletNumber012.
  ///
  /// In ar, this message translates to:
  /// **'رقم محفظة أورانج كاش (012)'**
  String get orangeCashWalletNumber012;

  /// No description provided for @etisalatCashWalletNumber011.
  ///
  /// In ar, this message translates to:
  /// **'رقم محفظة اتصالات كاش (011)'**
  String get etisalatCashWalletNumber011;

  /// No description provided for @vodafoneCash.
  ///
  /// In ar, this message translates to:
  /// **'فودافون كاش'**
  String get vodafoneCash;

  /// No description provided for @instapay.
  ///
  /// In ar, this message translates to:
  /// **'إنستا باي'**
  String get instapay;

  /// No description provided for @orangeCash.
  ///
  /// In ar, this message translates to:
  /// **'أورانج كاش'**
  String get orangeCash;

  /// No description provided for @etisalatCash.
  ///
  /// In ar, this message translates to:
  /// **'اتصالات كاش'**
  String get etisalatCash;

  /// No description provided for @mobileWalletNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم محفظة الهاتف المحمول'**
  String get mobileWalletNumber;

  /// No description provided for @pleaseEnterTheRequiredDetails.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال البيانات المطلوبة'**
  String get pleaseEnterTheRequiredDetails;

  /// No description provided for @pleaseEnterAValidVodafone.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم فودافون صحيح يبدأ بـ 010 ومكون من 11 رقم'**
  String get pleaseEnterAValidVodafone;

  /// No description provided for @pleaseEnterAValidOrange.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم أورانج صحيح يبدأ بـ 012 ومكون من 11 رقم'**
  String get pleaseEnterAValidOrange;

  /// No description provided for @pleaseEnterAValidEtisalat.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم اتصالات صحيح يبدأ بـ 011 ومكون من 11 رقم'**
  String get pleaseEnterAValidEtisalat;

  /// No description provided for @pleaseEnterAValidInstapay.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال عنوان إنستا باي أو رقم هاتف صحيح'**
  String get pleaseEnterAValidInstapay;

  /// No description provided for @youWillGetAMessage.
  ///
  /// In ar, this message translates to:
  /// **'ستصلك رسالة على المحفظة لتأكيد العملية بالرقم السري.'**
  String get youWillGetAMessage;

  /// No description provided for @paymentSuccessful.
  ///
  /// In ar, this message translates to:
  /// **'تم الدفع بنجاح'**
  String get paymentSuccessful;

  /// No description provided for @yourBookingWithOnIs.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد حجزك مع {p1} يوم {p2} - {p3}.'**
  String yourBookingWithOnIs(Object p1, Object p2, Object p3);

  /// No description provided for @securePaymobPaymentGateway.
  ///
  /// In ar, this message translates to:
  /// **'بوابة دفع Paymob الآمنة'**
  String get securePaymobPaymentGateway;

  /// No description provided for @completingTheTransactionViaPaymob.
  ///
  /// In ar, this message translates to:
  /// **'جارِ إتمام المعاملة عبر Paymob...'**
  String get completingTheTransactionViaPaymob;

  /// No description provided for @reviewTheBookingDetailsBefore.
  ///
  /// In ar, this message translates to:
  /// **'راجع بيانات الحجز قبل تأكيد الدفع التجريبي'**
  String get reviewTheBookingDetailsBefore;

  /// No description provided for @doctor.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب'**
  String get doctor;

  /// No description provided for @appointment.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get appointment;

  /// No description provided for @confirmDemoPayment.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدفع التجريبي'**
  String get confirmDemoPayment;

  /// No description provided for @thisIsADemoDesign2.
  ///
  /// In ar, this message translates to:
  /// **'هذا نموذج تصميمي تجريبي — لن يتم خصم أموال حقيقية.'**
  String get thisIsADemoDesign2;

  /// No description provided for @yourAppointmentWithWasCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء موعدك مع {p1} ونقله للمواعيد السابقة/الملغاة'**
  String yourAppointmentWithWasCancelled(Object p1);

  /// No description provided for @youLeftTheWaitlistOf.
  ///
  /// In ar, this message translates to:
  /// **'تم الخروج من قائمة انتظار {p1}'**
  String youLeftTheWaitlistOf(Object p1);

  /// No description provided for @liveQueueTracking.
  ///
  /// In ar, this message translates to:
  /// **'تتبع الطابور اللحظي'**
  String get liveQueueTracking;

  /// No description provided for @thisDoctorIsNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'الدكتور ده مش متاح دلوقتي'**
  String get thisDoctorIsNotAvailable;

  /// No description provided for @anErrorOccurredWhileLoading2.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تحميل الصفحة'**
  String get anErrorOccurredWhileLoading2;

  /// No description provided for @couldNotLoadDoctors.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الأطباء'**
  String get couldNotLoadDoctors;

  /// No description provided for @couldNotLoadTheProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الملف الشخصي'**
  String get couldNotLoadTheProfile;

  /// No description provided for @photoUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الصورة'**
  String get photoUpdated;

  /// No description provided for @couldNotPickThePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تعذر اختيار الصورة'**
  String get couldNotPickThePhoto;

  /// No description provided for @youCannotCancelAnAppointment.
  ///
  /// In ar, this message translates to:
  /// **'مش ممكن تلغي الموعد قبل معاده بأقل من ساعتين'**
  String get youCannotCancelAnAppointment;

  /// No description provided for @couldNotLoadTheSession.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل بيانات الجلسة'**
  String get couldNotLoadTheSession;

  /// No description provided for @medicinesAddedToTheCurrent.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الأدوية للروشتة الحالية'**
  String get medicinesAddedToTheCurrent;

  /// No description provided for @couldNotLoadTheDashboard.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل لوحة التحكم'**
  String get couldNotLoadTheDashboard;

  /// No description provided for @theClinicIsNowOpen.
  ///
  /// In ar, this message translates to:
  /// **'تم فتح العيادة للحجوزات'**
  String get theClinicIsNowOpen;

  /// No description provided for @newBookingsAreNowClosed.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق الحجوزات الجديدة'**
  String get newBookingsAreNowClosed;

  /// No description provided for @couldNotLoadTheMedical.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل السجل الطبي'**
  String get couldNotLoadTheMedical;

  /// No description provided for @notesSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الملاحظات'**
  String get notesSaved;

  /// No description provided for @couldNotSaveTheNotes.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الملاحظات'**
  String get couldNotSaveTheNotes;

  /// No description provided for @couldNotLoadThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الروشتة'**
  String get couldNotLoadThePrescription;

  /// No description provided for @addAtLeastOneMedicine.
  ///
  /// In ar, this message translates to:
  /// **'أضف دواءً واحداً على الأقل'**
  String get addAtLeastOneMedicine;

  /// No description provided for @prescriptionSavedAndSentTo.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ وإرسال الروشتة للمريض {p1}'**
  String prescriptionSavedAndSentTo(Object p1);

  /// No description provided for @couldNotSaveThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الروشتة'**
  String get couldNotSaveThePrescription;

  /// No description provided for @couldNotLoadTheData.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل البيانات'**
  String get couldNotLoadTheData;

  /// No description provided for @noChangesToSave.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تغييرات للحفظ'**
  String get noChangesToSave;

  /// No description provided for @changesSaved2.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات'**
  String get changesSaved2;

  /// No description provided for @couldNotSaveTheChanges.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ التعديلات'**
  String get couldNotSaveTheChanges;

  /// No description provided for @changesCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء التغييرات'**
  String get changesCancelled;

  /// No description provided for @couldNotLoadTheSchedule.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الجدول'**
  String get couldNotLoadTheSchedule;

  /// No description provided for @hoursAppliedToAllOpen.
  ///
  /// In ar, this message translates to:
  /// **'تم تطبيق ساعات {p1} على كل الأيام المفتوحة.'**
  String hoursAppliedToAllOpen(Object p1);

  /// No description provided for @thisDateIsAlreadyAdded.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ ده مضاف بالفعل.'**
  String get thisDateIsAlreadyAdded;

  /// No description provided for @dayOffAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الإجازة.'**
  String get dayOffAdded;

  /// No description provided for @defaultSettingsRestored.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة الإعدادات الافتراضية.'**
  String get defaultSettingsRestored;

  /// No description provided for @checkTheHighlightedFieldsBefore.
  ///
  /// In ar, this message translates to:
  /// **'راجعي الحقول المحددة قبل الحفظ.'**
  String get checkTheHighlightedFieldsBefore;

  /// No description provided for @workScheduleSavedAndUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ وتحديث جدول العمل.'**
  String get workScheduleSavedAndUpdated;

  /// No description provided for @couldNotSaveTheSchedule.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الجدول'**
  String get couldNotSaveTheSchedule;

  /// No description provided for @couldNotLoadTheMedicine.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل قاعدة بيانات الأدوية'**
  String get couldNotLoadTheMedicine;

  /// No description provided for @noPatientIsInThe.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مريض داخل الكشف حاليًا'**
  String get noPatientIsInThe;

  /// No description provided for @thePatientWillAppearHere.
  ///
  /// In ar, this message translates to:
  /// **'هيظهر المريض هنا أول ما المساعد يدخّله الكشف.'**
  String get thePatientWillAppearHere;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @lastPrescriptionIssuedToThe.
  ///
  /// In ar, this message translates to:
  /// **'آخر روشتة صُرفت للمريض'**
  String get lastPrescriptionIssuedToThe;

  /// No description provided for @currentConsultationSession.
  ///
  /// In ar, this message translates to:
  /// **'جلسة الكشف الطبي الحالية'**
  String get currentConsultationSession;

  /// No description provided for @sessionTimeMinutes.
  ///
  /// In ar, this message translates to:
  /// **'●  مدة الجلسة: {p1} دقيقة'**
  String sessionTimeMinutes(Object p1);

  /// No description provided for @yearsOld2.
  ///
  /// In ar, this message translates to:
  /// **'{p1} سنة'**
  String yearsOld2(Object p1);

  /// No description provided for @openMedicalRecordAndScans.
  ///
  /// In ar, this message translates to:
  /// **'فتح السجل الطبي والأشعة'**
  String get openMedicalRecordAndScans;

  /// No description provided for @writeAnEPrescription.
  ///
  /// In ar, this message translates to:
  /// **'كتابة روشتة إلكترونية'**
  String get writeAnEPrescription;

  /// No description provided for @addMedicinesDosesAndRequired.
  ///
  /// In ar, this message translates to:
  /// **'إضافة أدوية، جرعات، وتحاليل مطلوبة'**
  String get addMedicinesDosesAndRequired;

  /// No description provided for @createANewPrescription.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء روشتة جديدة'**
  String get createANewPrescription;

  /// No description provided for @addedToThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإضافة للروشتة'**
  String get addedToThePrescription;

  /// No description provided for @repeatThePreviousPrescription.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تكرار الروشتة السابقة'**
  String get repeatThePreviousPrescription;

  /// No description provided for @referForFollowUpRequest.
  ///
  /// In ar, this message translates to:
  /// **'تحويل للمتابعة / طلب تحاليل'**
  String get referForFollowUpRequest;

  /// No description provided for @goToTestRequestsFollow.
  ///
  /// In ar, this message translates to:
  /// **'الانتقال إلى طلب التحاليل / المتابعة'**
  String get goToTestRequestsFollow;

  /// No description provided for @endSessionAndCallThe.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الجلسة واستدعاء المريض التالي'**
  String get endSessionAndCallThe;

  /// No description provided for @endTheSessionOf.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء جلسة {p1}؟'**
  String endTheSessionOf(Object p1);

  /// No description provided for @theNotesWillBeSaved.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حفظ الملاحظات واستدعاء المريض التالي في الطابور.'**
  String get theNotesWillBeSaved;

  /// No description provided for @confirmEnding.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإنهاء'**
  String get confirmEnding;

  /// No description provided for @callingTheNextPatientNumber.
  ///
  /// In ar, this message translates to:
  /// **' جارٍ استدعاء المريض التالي: {p1} (رقم {p2})'**
  String callingTheNextPatientNumber(Object p1, Object p2);

  /// No description provided for @sessionEnded.
  ///
  /// In ar, this message translates to:
  /// **'تم إنهاء الجلسة'**
  String get sessionEnded;

  /// No description provided for @sessionTimeMinutes2.
  ///
  /// In ar, this message translates to:
  /// **'مدة الجلسة {p1} دقيقة.{p2}'**
  String sessionTimeMinutes2(Object p1, Object p2);

  /// No description provided for @startTheNextPatientS.
  ///
  /// In ar, this message translates to:
  /// **'بدء جلسة المريض التالي'**
  String get startTheNextPatientS;

  /// No description provided for @showTheSessionAgain.
  ///
  /// In ar, this message translates to:
  /// **'عرض الجلسة من جديد'**
  String get showTheSessionAgain;

  /// No description provided for @todayAtAGlance.
  ///
  /// In ar, this message translates to:
  /// **'نظرة سريعة على اليوم'**
  String get todayAtAGlance;

  /// No description provided for @todaySCases.
  ///
  /// In ar, this message translates to:
  /// **'حالات اليوم'**
  String get todaySCases;

  /// No description provided for @cases.
  ///
  /// In ar, this message translates to:
  /// **'حالة'**
  String get cases;

  /// No description provided for @seenWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{p1} تم الكشف • {p2} في الانتظار'**
  String seenWaiting(Object p1, Object p2);

  /// No description provided for @todaySCollection.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل اليوم'**
  String get todaySCollection;

  /// No description provided for @egp2.
  ///
  /// In ar, this message translates to:
  /// **'ج.م'**
  String get egp2;

  /// No description provided for @cashAndOnline.
  ///
  /// In ar, this message translates to:
  /// **'كاش وأونلاين'**
  String get cashAndOnline;

  /// No description provided for @thisWeekSCollection.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل الأسبوع'**
  String get thisWeekSCollection;

  /// No description provided for @last7Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get last7Days;

  /// No description provided for @quickActions.
  ///
  /// In ar, this message translates to:
  /// **'الإجراءات السريعة'**
  String get quickActions;

  /// No description provided for @startANewConsultation.
  ///
  /// In ar, this message translates to:
  /// **'بدء كشف جديد'**
  String get startANewConsultation;

  /// No description provided for @startWithTheNextCase.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بالحالة التالية في الدور'**
  String get startWithTheNextCase;

  /// No description provided for @inviteAnAssistant.
  ///
  /// In ar, this message translates to:
  /// **'دعوة مساعد'**
  String get inviteAnAssistant;

  /// No description provided for @sendAnInvitationToTheir.
  ///
  /// In ar, this message translates to:
  /// **'ابعت دعوة على إيميله'**
  String get sendAnInvitationToTheir;

  /// No description provided for @medicineGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليل الأدوية'**
  String get medicineGuide;

  /// No description provided for @searchByNameOrIngredient.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم أو المادة'**
  String get searchByNameOrIngredient;

  /// No description provided for @todaySAppointments.
  ///
  /// In ar, this message translates to:
  /// **'جدول مواعيد اليوم'**
  String get todaySAppointments;

  /// No description provided for @clinicOpen.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مفتوحة 🟢'**
  String get clinicOpen;

  /// No description provided for @clinicClosed.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مغلقة 🔴'**
  String get clinicClosed;

  /// No description provided for @acceptingPatientsAndBookingsNow.
  ///
  /// In ar, this message translates to:
  /// **'تستقبل المرضى والحجوزات الآن'**
  String get acceptingPatientsAndBookingsNow;

  /// No description provided for @newBookingsAreTemporarilyPaused.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات الجديدة متوقفة مؤقتاً'**
  String get newBookingsAreTemporarilyPaused;

  /// No description provided for @clinicClosed2.
  ///
  /// In ar, this message translates to:
  /// **'{p1}: العيادة مقفولة'**
  String clinicClosed2(Object p1);

  /// No description provided for @fromTo.
  ///
  /// In ar, this message translates to:
  /// **'{p1}: من {p2} حتى {p3}'**
  String fromTo(Object p1, Object p2, Object p3);

  /// No description provided for @workingHours2.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get workingHours2;

  /// No description provided for @sent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال'**
  String get sent;

  /// No description provided for @enterTheAssistantSEmail.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إيميل المساعد. لما يسجل بنفس الإيميل كمساعد هيتربط بيك تلقائيًا.'**
  String get enterTheAssistantSEmail;

  /// No description provided for @sending.
  ///
  /// In ar, this message translates to:
  /// **'جاري الإرسال...'**
  String get sending;

  /// No description provided for @sendInvitation.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الدعوة'**
  String get sendInvitation;

  /// No description provided for @pendingInvitations.
  ///
  /// In ar, this message translates to:
  /// **'دعوات في الانتظار'**
  String get pendingInvitations;

  /// No description provided for @cancelInvitation.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الدعوة'**
  String get cancelInvitation;

  /// No description provided for @linkedAssistants.
  ///
  /// In ar, this message translates to:
  /// **'المساعدون المرتبطون'**
  String get linkedAssistants;

  /// No description provided for @unlink.
  ///
  /// In ar, this message translates to:
  /// **'فك الارتباط'**
  String get unlink;

  /// No description provided for @schedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get schedule;

  /// No description provided for @myAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get myAccount;

  /// No description provided for @createAnEPrescription.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء روشتة إلكترونية'**
  String get createAnEPrescription;

  /// No description provided for @previewPrescription.
  ///
  /// In ar, this message translates to:
  /// **'معاينة الروشتة'**
  String get previewPrescription;

  /// No description provided for @diagnosis.
  ///
  /// In ar, this message translates to:
  /// **'التشخيص: '**
  String get diagnosis;

  /// No description provided for @selectedMedicines.
  ///
  /// In ar, this message translates to:
  /// **'الأدوية المحددة ({p1})'**
  String selectedMedicines(Object p1);

  /// No description provided for @medicineCatalog.
  ///
  /// In ar, this message translates to:
  /// **'كتالوج الأدوية'**
  String get medicineCatalog;

  /// No description provided for @noMedicinesInThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أدوية في الروشتة'**
  String get noMedicinesInThePrescription;

  /// No description provided for @addAMedicineOrSearch.
  ///
  /// In ar, this message translates to:
  /// **'أضف دواءً أو ابحث في كتالوج الأدوية.'**
  String get addAMedicineOrSearch;

  /// No description provided for @addAnotherMedicine.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دواء آخر'**
  String get addAnotherMedicine;

  /// No description provided for @medicineName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الدواء'**
  String get medicineName;

  /// No description provided for @deleteMedicine.
  ///
  /// In ar, this message translates to:
  /// **'حذف الدواء'**
  String get deleteMedicine;

  /// No description provided for @timesPerDay.
  ///
  /// In ar, this message translates to:
  /// **'عدد المرات'**
  String get timesPerDay;

  /// No description provided for @treatmentDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة العلاج'**
  String get treatmentDuration;

  /// No description provided for @instructionsWithFood.
  ///
  /// In ar, this message translates to:
  /// **'التعليمات مع الأكل'**
  String get instructionsWithFood;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// No description provided for @requiredTestsAndScansOptional.
  ///
  /// In ar, this message translates to:
  /// **'التحاليل والأشعة المطلوبة (اختياري)'**
  String get requiredTestsAndScansOptional;

  /// No description provided for @selected2.
  ///
  /// In ar, this message translates to:
  /// **'{p1} محدد'**
  String selected2(Object p1);

  /// No description provided for @enterAnotherTestOrScan.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم تحليل أو أشعة أخرى'**
  String get enterAnotherTestOrScan;

  /// No description provided for @doctorSInstructions.
  ///
  /// In ar, this message translates to:
  /// **'تعليمات الطبيب'**
  String get doctorSInstructions;

  /// No description provided for @writeAdviceAndInstructionsFor.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نصائح وتعليمات للمريض...'**
  String get writeAdviceAndInstructionsFor;

  /// No description provided for @digitalSignature.
  ///
  /// In ar, this message translates to:
  /// **'التوقيع الرقمي'**
  String get digitalSignature;

  /// No description provided for @theStampAndSignatureAppear.
  ///
  /// In ar, this message translates to:
  /// **'يظهر الختم والتوقيع تلقائياً على الروشتة عند الحفظ والإرسال.'**
  String get theStampAndSignatureAppear;

  /// No description provided for @previewPrescriptionLayout.
  ///
  /// In ar, this message translates to:
  /// **'معاينة شكل الروشتة'**
  String get previewPrescriptionLayout;

  /// No description provided for @prescriptionSavedForPatient.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الروشتة للمريض {p1}'**
  String prescriptionSavedForPatient(Object p1);

  /// No description provided for @saveAndSendThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وإرسال الروشتة للمريض'**
  String get saveAndSendThePrescription;

  /// No description provided for @age2.
  ///
  /// In ar, this message translates to:
  /// **'السن'**
  String get age2;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @diagnosis2.
  ///
  /// In ar, this message translates to:
  /// **'التشخيص'**
  String get diagnosis2;

  /// No description provided for @noMedicinesAddedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أدوية بعد.'**
  String get noMedicinesAddedYet;

  /// No description provided for @note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة: {p1}'**
  String note(Object p1);

  /// No description provided for @requiredTestsAndScans.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب من تحاليل وأشعة'**
  String get requiredTestsAndScans;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @previewOnlyNotSavedYet.
  ///
  /// In ar, this message translates to:
  /// **'معاينة فقط، لم تُحفظ بعد'**
  String get previewOnlyNotSavedYet;

  /// No description provided for @okBackToEditing.
  ///
  /// In ar, this message translates to:
  /// **'تمام، العودة للتعديل'**
  String get okBackToEditing;

  /// No description provided for @pleaseCorrectTheHighlightedFields.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تصحيح الحقول المظللة'**
  String get pleaseCorrectTheHighlightedFields;

  /// No description provided for @profilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'الصورة الشخصية'**
  String get profilePhoto;

  /// No description provided for @basicInformation.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الأساسية'**
  String get basicInformation;

  /// No description provided for @fullName2.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالكامل'**
  String get fullName2;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// No description provided for @nationalId.
  ///
  /// In ar, this message translates to:
  /// **'الرقم القومي'**
  String get nationalId;

  /// No description provided for @qualificationsAndDegree.
  ///
  /// In ar, this message translates to:
  /// **'المؤهلات والدرجة العلمية'**
  String get qualificationsAndDegree;

  /// No description provided for @mainSpecialty.
  ///
  /// In ar, this message translates to:
  /// **'التخصص الرئيسي'**
  String get mainSpecialty;

  /// No description provided for @practiceLicenseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم ترخيص مزاولة المهنة'**
  String get practiceLicenseNumber;

  /// No description provided for @writeAboutYourExperienceCareer.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نبذة عن خبراتك ومسيرتك المهنية وأبرز إنجازاتك...'**
  String get writeAboutYourExperienceCareer;

  /// No description provided for @pricingAndAddress.
  ///
  /// In ar, this message translates to:
  /// **'تسعير الخدمات والعنوان'**
  String get pricingAndAddress;

  /// No description provided for @consultationFollowUpPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الاستشارة / الإعادة'**
  String get consultationFollowUpPrice;

  /// No description provided for @enterTheFollowUpPrice.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر الإعادة'**
  String get enterTheFollowUpPrice;

  /// No description provided for @editPersonalAndProfessionalInformation.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات الشخصية والمهنية'**
  String get editPersonalAndProfessionalInformation;

  /// No description provided for @saving.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ...'**
  String get saving;

  /// No description provided for @save2.
  ///
  /// In ar, this message translates to:
  /// **'حفظ 💾'**
  String get save2;

  /// No description provided for @changeProfilePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة الشخصية'**
  String get changeProfilePhoto;

  /// No description provided for @aFormalPhotoInMedical.
  ///
  /// In ar, this message translates to:
  /// **'يفضل صورة رسمية بالزي الطبي بحجم أقصى 5 ميجابايت'**
  String get aFormalPhotoInMedical;

  /// No description provided for @subSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات الفرعية'**
  String get subSpecialties;

  /// No description provided for @cancelChanges.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التغييرات'**
  String get cancelChanges;

  /// No description provided for @saveChangesAndRepublish.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات وإعادة النشر'**
  String get saveChangesAndRepublish;

  /// No description provided for @addASubSpecialty.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تخصص فرعي'**
  String get addASubSpecialty;

  /// No description provided for @specialtyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم التخصص'**
  String get specialtyName;

  /// No description provided for @enterTheSpecialtyName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم التخصص'**
  String get enterTheSpecialtyName;

  /// No description provided for @chooseTheDayOffDate.
  ///
  /// In ar, this message translates to:
  /// **'اختاري تاريخ الإجازة'**
  String get chooseTheDayOffDate;

  /// No description provided for @select.
  ///
  /// In ar, this message translates to:
  /// **'اختيار'**
  String get select;

  /// No description provided for @appointmentAndWorkScheduleSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات جدول المواعيد والعمل'**
  String get appointmentAndWorkScheduleSettings;

  /// No description provided for @notSaved.
  ///
  /// In ar, this message translates to:
  /// **'غير محفوظ'**
  String get notSaved;

  /// No description provided for @enterANumberFrom1.
  ///
  /// In ar, this message translates to:
  /// **'أدخلي رقمًا من 1 إلى 60.'**
  String get enterANumberFrom1;

  /// No description provided for @theMaximumIsLargerThan.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى أكبر من سعة أطول يوم ({p1} موعد).'**
  String theMaximumIsLargerThan(Object p1);

  /// No description provided for @bookingStopsAutomaticallyWhenThis.
  ///
  /// In ar, this message translates to:
  /// **'يتوقف الحجز تلقائيًا عند الوصول لهذا العدد.'**
  String get bookingStopsAutomaticallyWhenThis;

  /// No description provided for @generalSessionSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الجلسة العامة'**
  String get generalSessionSettings;

  /// No description provided for @visitDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة الكشف'**
  String get visitDuration;

  /// No description provided for @maximumVisitsPatientsDay.
  ///
  /// In ar, this message translates to:
  /// **'أقصى عدد كشوفات (مريض/يوم)'**
  String get maximumVisitsPatientsDay;

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'{p1} دقيقة'**
  String minutes(Object p1);

  /// No description provided for @setClinicDaysAndHours.
  ///
  /// In ar, this message translates to:
  /// **'تحديد أيام وساعات العيادة'**
  String get setClinicDaysAndHours;

  /// No description provided for @daysHoursPerWeek.
  ///
  /// In ar, this message translates to:
  /// **'{p1} أيام · {p2} ساعة أسبوعيًا'**
  String daysHoursPerWeek(Object p1, Object p2);

  /// No description provided for @openForBooking.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح للحجز'**
  String get openForBooking;

  /// No description provided for @weeklyDayOffClosed.
  ///
  /// In ar, this message translates to:
  /// **'عطلة أسبوعية (مغلق)'**
  String get weeklyDayOffClosed;

  /// No description provided for @dayOffClosed.
  ///
  /// In ar, this message translates to:
  /// **'يوم إجازة (مغلق)'**
  String get dayOffClosed;

  /// No description provided for @startOfWork.
  ///
  /// In ar, this message translates to:
  /// **'بداية العمل'**
  String get startOfWork;

  /// No description provided for @endOfWork.
  ///
  /// In ar, this message translates to:
  /// **'نهاية العمل'**
  String get endOfWork;

  /// No description provided for @theEndTimeMustBe.
  ///
  /// In ar, this message translates to:
  /// **'وقت النهاية لازم يكون بعد وقت البداية.'**
  String get theEndTimeMustBe;

  /// No description provided for @fitsVisitAppointments.
  ///
  /// In ar, this message translates to:
  /// **'يتسع لـ {p1} موعد كشف'**
  String fitsVisitAppointments(Object p1);

  /// No description provided for @applyToAllOpenDays.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق على كل الأيام المفتوحة'**
  String get applyToAllOpenDays;

  /// No description provided for @upcomingDaysOffAndExceptions.
  ///
  /// In ar, this message translates to:
  /// **'الإجازات القادمة والاستثناءات'**
  String get upcomingDaysOffAndExceptions;

  /// No description provided for @noUpcomingDaysOff.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إجازات قادمة.'**
  String get noUpcomingDaysOff;

  /// No description provided for @addANewDayOff.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إجازة جديدة'**
  String get addANewDayOff;

  /// No description provided for @reasonForTheDayOff.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإجازة (اختياري)'**
  String get reasonForTheDayOff;

  /// No description provided for @examplePersonalLeave.
  ///
  /// In ar, this message translates to:
  /// **'مثال: إجازة شخصية'**
  String get examplePersonalLeave;

  /// No description provided for @dayOffDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإجازة'**
  String get dayOffDate;

  /// No description provided for @addDayOff.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الإجازة'**
  String get addDayOff;

  /// No description provided for @resetToDefault.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الضبط للافتراضي'**
  String get resetToDefault;

  /// No description provided for @saving2.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ…'**
  String get saving2;

  /// No description provided for @checkFieldsBeforeSaving.
  ///
  /// In ar, this message translates to:
  /// **'راجعي {p1} حقل قبل الحفظ'**
  String checkFieldsBeforeSaving(Object p1);

  /// No description provided for @saveAndUpdateTheWork.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وتحديث جدول العمل'**
  String get saveAndUpdateTheWork;

  /// No description provided for @informationAndPricesAreFor.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات والأسعار للاسترشاد فقط وقد تتغير. راجعي هيئة الدواء المصرية أو الصيدلي قبل الصرف.'**
  String get informationAndPricesAreFor;

  /// No description provided for @startBySearchingForA.
  ///
  /// In ar, this message translates to:
  /// **'ابدئي بالبحث عن دواء'**
  String get startBySearchingForA;

  /// No description provided for @typeTheMedicineNameIn.
  ///
  /// In ar, this message translates to:
  /// **'اكتبي اسم الدواء بالعربي أو الإنجليزي أو المادة الفعالة، أو اختاري تصنيفًا.'**
  String get typeTheMedicineNameIn;

  /// No description provided for @noMedicinesMatchTheSearch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أدوية مطابقة للبحث'**
  String get noMedicinesMatchTheSearch;

  /// No description provided for @tryChangingTheSearchTerm.
  ///
  /// In ar, this message translates to:
  /// **'جرّبي تغيير كلمة البحث أو اختيار تصنيف آخر.'**
  String get tryChangingTheSearchTerm;

  /// No description provided for @showMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get showMore;

  /// No description provided for @egyptianMedicineAndAlternativesGuide.
  ///
  /// In ar, this message translates to:
  /// **'دليل الأدوية والبدائل المصرية'**
  String get egyptianMedicineAndAlternativesGuide;

  /// No description provided for @medicinesAddedToThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'📋 الأدوية المضافة للروشتة: {p1}'**
  String medicinesAddedToThePrescription(Object p1);

  /// No description provided for @searchByMedicineNameOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الدواء أو المادة الفعالة...'**
  String get searchByMedicineNameOr;

  /// No description provided for @medicinesSelected.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار {p1} أدوية'**
  String medicinesSelected(Object p1);

  /// No description provided for @confirmPrescription.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الروشتة'**
  String get confirmPrescription;

  /// No description provided for @medicinesAddedToThePrescription2.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة {p1} أدوية للروشتة'**
  String medicinesAddedToThePrescription2(Object p1);

  /// No description provided for @previewOfTheListThat.
  ///
  /// In ar, this message translates to:
  /// **'معاينة القائمة التي ستُرسل إلى شاشة الروشتة الإلكترونية'**
  String get previewOfTheListThat;

  /// No description provided for @addToPrescriptionAndGo.
  ///
  /// In ar, this message translates to:
  /// **'إضافة للروشتة والعودة'**
  String get addToPrescriptionAndGo;

  /// No description provided for @backToTheGuide.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الدليل'**
  String get backToTheGuide;

  /// No description provided for @activeIngredient.
  ///
  /// In ar, this message translates to:
  /// **'المادة الفعالة: '**
  String get activeIngredient;

  /// No description provided for @manufacturer.
  ///
  /// In ar, this message translates to:
  /// **'الشركة: {p1}'**
  String manufacturer(Object p1);

  /// No description provided for @priceNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'السعر غير متوفر'**
  String get priceNotAvailable;

  /// No description provided for @noAlternativesWithTheSame.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد بدائل بنفس المادة الفعالة'**
  String get noAlternativesWithTheSame;

  /// No description provided for @showAlternativesWithTheSame.
  ///
  /// In ar, this message translates to:
  /// **'عرض البدائل بنفس المادة الفعالة ({p1})'**
  String showAlternativesWithTheSame(Object p1);

  /// No description provided for @removeFromThePrescription.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من الروشتة'**
  String get removeFromThePrescription;

  /// No description provided for @addToTheCurrentPrescription.
  ///
  /// In ar, this message translates to:
  /// **'إضافة للروشتة الحالية'**
  String get addToTheCurrentPrescription;

  /// No description provided for @egyptianAlternativesAndEquivalents.
  ///
  /// In ar, this message translates to:
  /// **'البدائل والمثائل المصرية'**
  String get egyptianAlternativesAndEquivalents;

  /// No description provided for @originalMedicine.
  ///
  /// In ar, this message translates to:
  /// **'الدواء الأصلي'**
  String get originalMedicine;

  /// No description provided for @saveEgp.
  ///
  /// In ar, this message translates to:
  /// **'توفير {p1} ج.م'**
  String saveEgp(Object p1);

  /// No description provided for @selected3.
  ///
  /// In ar, this message translates to:
  /// **'تم الاختيار'**
  String get selected3;

  /// No description provided for @selectAsAlternative.
  ///
  /// In ar, this message translates to:
  /// **'اختيار كبديل'**
  String get selectAsAlternative;

  /// No description provided for @alternativesShareTheSameActive.
  ///
  /// In ar, this message translates to:
  /// **'البدائل بنفس المادة الفعالة فقط؛ تأكدي من التركيز والشكل الدوائي. {p1}'**
  String alternativesShareTheSameActive(Object p1);

  /// No description provided for @patient.
  ///
  /// In ar, this message translates to:
  /// **'المريض'**
  String get patient;

  /// No description provided for @dayOff.
  ///
  /// In ar, this message translates to:
  /// **'إجازة'**
  String get dayOff;

  /// No description provided for @pm.
  ///
  /// In ar, this message translates to:
  /// **'مساءً'**
  String get pm;

  /// No description provided for @am.
  ///
  /// In ar, this message translates to:
  /// **'صباحًا'**
  String get am;

  /// No description provided for @couldNotLoadTodayS.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات اليوم'**
  String get couldNotLoadTodayS;

  /// No description provided for @couldNotLoadTheQueue.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطابور'**
  String get couldNotLoadTheQueue;

  /// No description provided for @theClinicIsClosed.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مغلقة'**
  String get theClinicIsClosed;

  /// No description provided for @noPatientsWaiting.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى بالانتظار'**
  String get noPatientsWaiting;

  /// No description provided for @patientEnteredTheClinic.
  ///
  /// In ar, this message translates to:
  /// **'دخل المريض #{p1} إلى العيادة'**
  String patientEnteredTheClinic(Object p1);

  /// No description provided for @couldNotLoadTheData2.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل البيانات'**
  String get couldNotLoadTheData2;

  /// No description provided for @dataSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ البيانات'**
  String get dataSaved;

  /// No description provided for @couldNotSaveTheData.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ البيانات، حاول مرة أخرى'**
  String get couldNotSaveTheData;

  /// No description provided for @photoChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير الصورة'**
  String get photoChanged;

  /// No description provided for @dataVerifiedThePasswordChange.
  ///
  /// In ar, this message translates to:
  /// **'تم التحقق من البيانات. تغيير كلمة المرور هيتفعّل لما نربطه بالسيرفر'**
  String get dataVerifiedThePasswordChange;

  /// No description provided for @theLiveQueueOnlyWorks.
  ///
  /// In ar, this message translates to:
  /// **'الطابور التفاعلي بيشتغل يوم الكشف بس — ده عرض ليوم جاي'**
  String get theLiveQueueOnlyWorks;

  /// No description provided for @finishTheCurrentVisitFirst.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ الكشف الحالي أولاً'**
  String get finishTheCurrentVisitFirst;

  /// No description provided for @noPatientInside.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مريض بالداخل'**
  String get noPatientInside;

  /// No description provided for @visitDoneAndPatientLeft.
  ///
  /// In ar, this message translates to:
  /// **'تم الكشف والخروج — جاهز لإدخال المريض التالي'**
  String get visitDoneAndPatientLeft;

  /// No description provided for @wasReturnedToTheQueue.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد {p1} إلى الطابور'**
  String wasReturnedToTheQueue(Object p1);

  /// No description provided for @noNextPatient.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مريض تالي'**
  String get noNextPatient;

  /// No description provided for @noOtherPatientIsWaiting.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مريض تاني في الانتظار — مينفعش يترجّع'**
  String get noOtherPatientIsWaiting;

  /// No description provided for @wasMovedToTheFront.
  ///
  /// In ar, this message translates to:
  /// **'أُعيد {p1} لأول قايمة الانتظار'**
  String wasMovedToTheFront(Object p1);

  /// No description provided for @markedAsAbsent.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل كغائب'**
  String get markedAsAbsent;

  /// No description provided for @enterAValidEmail.
  ///
  /// In ar, this message translates to:
  /// **'اكتب إيميل صحيح'**
  String get enterAValidEmail;

  /// No description provided for @invitationSentTheAssistantShould.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الدعوة. المساعد يسجل بنفس الإيميل.'**
  String get invitationSentTheAssistantShould;

  /// No description provided for @youAreNotAllowedTo.
  ///
  /// In ar, this message translates to:
  /// **'مش مسموح لك تبعت الدعوة دي (الإيميل ممكن يكون مدعو من دكتور تاني)'**
  String get youAreNotAllowedTo;

  /// No description provided for @couldNotSendTheInvitation.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال الدعوة، جرّب تاني'**
  String get couldNotSendTheInvitation;

  /// No description provided for @invitationCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الدعوة'**
  String get invitationCancelled;

  /// No description provided for @couldNotCancelTheInvitation.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إلغاء الدعوة'**
  String get couldNotCancelTheInvitation;

  /// No description provided for @assistantUnlinked.
  ///
  /// In ar, this message translates to:
  /// **'تم فك ارتباط المساعد'**
  String get assistantUnlinked;

  /// No description provided for @couldNotUnlink.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فك الارتباط'**
  String get couldNotUnlink;

  /// No description provided for @couldNotLoadTheBooking.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طلبات الحجز'**
  String get couldNotLoadTheBooking;

  /// No description provided for @couldNotConfirmYourAppointment.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تأكيد موعدك'**
  String get couldNotConfirmYourAppointment;

  /// No description provided for @theClinicIsClosedOpen.
  ///
  /// In ar, this message translates to:
  /// **'العيادة مغلقة، افتحها الأول'**
  String get theClinicIsClosedOpen;

  /// No description provided for @dailyCapacityIsFullPatients.
  ///
  /// In ar, this message translates to:
  /// **'السعة اليومية اكتملت ({p1} مريض)'**
  String dailyCapacityIsFullPatients(Object p1);

  /// No description provided for @patientIsAlreadyInThe.
  ///
  /// In ar, this message translates to:
  /// **'المريض {p1} موجود في الطابور بالفعل'**
  String patientIsAlreadyInThe(Object p1);

  /// No description provided for @couldNotLoadTheRequests.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات'**
  String get couldNotLoadTheRequests;

  /// No description provided for @couldNotAddThePatient.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إضافة المريض للطابور، جرّب تاني'**
  String get couldNotAddThePatient;

  /// No description provided for @sAppointmentConfirmedAndA.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد موعد {p1} وإرسال إشعار له'**
  String sAppointmentConfirmedAndA(Object p1);

  /// No description provided for @noRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get noRequests;

  /// No description provided for @couldNotAcceptTheRequests.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قبول الطلبات، جرّب تاني'**
  String get couldNotAcceptTheRequests;

  /// No description provided for @requestsAcceptedAndTheirAppointments.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول {p1} طلبات وتأكيد مواعيدها'**
  String requestsAcceptedAndTheirAppointments(Object p1);

  /// No description provided for @requestsAcceptedAndFailedCapacity.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول {p1} طلبات، و{p2} طلب متعذر (سعة/تكرار/خطأ إرسال)'**
  String requestsAcceptedAndFailedCapacity(Object p1, Object p2);

  /// No description provided for @apologySentTo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الاعتذار إلى {p1}'**
  String apologySentTo(Object p1);

  /// No description provided for @filledInTheDataOf.
  ///
  /// In ar, this message translates to:
  /// **'تم ملء بيانات {p1}'**
  String filledInTheDataOf(Object p1);

  /// No description provided for @thisPatientIsAlreadyIn.
  ///
  /// In ar, this message translates to:
  /// **'المريض ده موجود في الطابور بالفعل'**
  String get thisPatientIsAlreadyIn;

  /// No description provided for @couldNotLoadTodayS2.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طابور اليوم، جرّب تاني'**
  String get couldNotLoadTodayS2;

  /// No description provided for @paidOnline.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع أونلاين 🟢'**
  String get paidOnline;

  /// No description provided for @cashAtTheClinic.
  ///
  /// In ar, this message translates to:
  /// **'كاش بالعيادة 🟡'**
  String get cashAtTheClinic;

  /// No description provided for @welcome3.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك يا {p1} 👋'**
  String welcome3(Object p1);

  /// No description provided for @clinicIsOpen.
  ///
  /// In ar, this message translates to:
  /// **'العيادة تعمل 🟢'**
  String get clinicIsOpen;

  /// No description provided for @theQueueIsOpenFor.
  ///
  /// In ar, this message translates to:
  /// **'الطابور مفتوح لاستقبال المرضى'**
  String get theQueueIsOpenFor;

  /// No description provided for @theQueueIsPaused.
  ///
  /// In ar, this message translates to:
  /// **'الطابور متوقف مؤقتاً'**
  String get theQueueIsPaused;

  /// No description provided for @todaySAttendance.
  ///
  /// In ar, this message translates to:
  /// **'حضور اليوم'**
  String get todaySAttendance;

  /// No description provided for @patients3.
  ///
  /// In ar, this message translates to:
  /// **'{p1} / {p2} مريض'**
  String patients3(Object p1, Object p2);

  /// No description provided for @enteredWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{p1} دخلوا | {p2} في الانتظار'**
  String enteredWaiting(Object p1, Object p2);

  /// No description provided for @cashCollected.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل الكاش'**
  String get cashCollected;

  /// No description provided for @finalAmountAtTheClinic.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ النهائي بالعيادة'**
  String get finalAmountAtTheClinic;

  /// No description provided for @smartWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار الذكية'**
  String get smartWaitlist;

  /// No description provided for @patients4.
  ///
  /// In ar, this message translates to:
  /// **'{p1} مرضى'**
  String patients4(Object p1);

  /// No description provided for @waitingForOpenings.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الشواغر'**
  String get waitingForOpenings;

  /// No description provided for @newManualBooking.
  ///
  /// In ar, this message translates to:
  /// **'حجز يدوي جديد'**
  String get newManualBooking;

  /// No description provided for @manageTheQueue.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الطابور'**
  String get manageTheQueue;

  /// No description provided for @currentPatientInside.
  ///
  /// In ar, this message translates to:
  /// **'المريض الحالي بالداخل'**
  String get currentPatientInside;

  /// No description provided for @ticketInsideNow.
  ///
  /// In ar, this message translates to:
  /// **'Ticket #{p1} - بالداخل الآن 🩺'**
  String ticketInsideNow(Object p1);

  /// No description provided for @callTheNextPatient.
  ///
  /// In ar, this message translates to:
  /// **'⏭️ استدعاء المريض التالي (#{p1})'**
  String callTheNextPatient(Object p1);

  /// No description provided for @showLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get showLess;

  /// No description provided for @showAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل ➔'**
  String get showAll;

  /// No description provided for @noPatientsWaiting2.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى في الانتظار'**
  String get noPatientsWaiting2;

  /// No description provided for @checkInANewWalk.
  ///
  /// In ar, this message translates to:
  /// **'➕ تسجيل دخول مريض جديد (Walk-in)'**
  String get checkInANewWalk;

  /// No description provided for @clinicVisitPaidOnline.
  ///
  /// In ar, this message translates to:
  /// **'كشف في العيادة (دفع أونلاين)'**
  String get clinicVisitPaidOnline;

  /// No description provided for @clinicVisitPayAtThe.
  ///
  /// In ar, this message translates to:
  /// **'كشف في العيادة (دفع في العيادة)'**
  String get clinicVisitPayAtThe;

  /// No description provided for @youWillBeLoggedOut.
  ///
  /// In ar, this message translates to:
  /// **'هتخرج من حسابك على الجهاز ده.'**
  String get youWillBeLoggedOut;

  /// No description provided for @couldNotLogOutPlease.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الخروج، حاول مرة أخرى'**
  String get couldNotLogOutPlease;

  /// No description provided for @assistant.
  ///
  /// In ar, this message translates to:
  /// **'المساعد'**
  String get assistant;

  /// No description provided for @city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get city;

  /// No description provided for @linkedDoctor.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب المرتبط'**
  String get linkedDoctor;

  /// No description provided for @notLinkedToADoctor.
  ///
  /// In ar, this message translates to:
  /// **'غير مرتبط بدكتور'**
  String get notLinkedToADoctor;

  /// No description provided for @languageSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ اللغة'**
  String get languageSaved;

  /// No description provided for @at2.
  ///
  /// In ar, this message translates to:
  /// **'📅 الساعة {p1}'**
  String at2(Object p1);

  /// No description provided for @at3.
  ///
  /// In ar, this message translates to:
  /// **'📅 {p1} - الساعة {p2}'**
  String at3(Object p1, Object p2);

  /// No description provided for @rejectSRequest.
  ///
  /// In ar, this message translates to:
  /// **'رفض طلب {p1}'**
  String rejectSRequest(Object p1);

  /// No description provided for @writeTheReasonForRejection.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الرفض (أو اختر سبب جاهز) ليصل الاعتذار للمريض.'**
  String get writeTheReasonForRejection;

  /// No description provided for @confirmCashBookings.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حجز الكاش'**
  String get confirmCashBookings;

  /// No description provided for @pendingRequests.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار: {p1} طلبات'**
  String pendingRequests(Object p1);

  /// No description provided for @cashBookingsWaitingForYour.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات كاش بانتظار تأكيدك. الحجز الأونلاين بيتأكد تلقائياً بعد الدفع.'**
  String get cashBookingsWaitingForYour;

  /// No description provided for @noPendingBookingRequestsRight.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات حجز معلقة حالياً!\\nجميع الحجوزات مؤكدة ✅'**
  String get noPendingBookingRequestsRight;

  /// No description provided for @reloadTheDemoRequests.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تحميل الطلبات التجريبية'**
  String get reloadTheDemoRequests;

  /// No description provided for @acceptAllInOneTap.
  ///
  /// In ar, this message translates to:
  /// **'✅ قبول الكل بنقرة واحدة ({p1})'**
  String acceptAllInOneTap(Object p1);

  /// No description provided for @noRequestsInThisCategory.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات في هذا التصنيف.'**
  String get noRequestsInThisCategory;

  /// No description provided for @bookedFromTheApp.
  ///
  /// In ar, this message translates to:
  /// **'حجز من التطبيق 📱'**
  String get bookedFromTheApp;

  /// No description provided for @viaTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'عبر قائمة الانتظار 🔔'**
  String get viaTheWaitlist;

  /// No description provided for @egp3.
  ///
  /// In ar, this message translates to:
  /// **'🩺 {p1} ({p2} ج.م)'**
  String egp3(Object p1, Object p2);

  /// No description provided for @waitingForPaymentAtThe.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الدفع بالعيادة 🟡'**
  String get waitingForPaymentAtThe;

  /// No description provided for @acceptAndConfirmTheAppointment.
  ///
  /// In ar, this message translates to:
  /// **'✅ قبول وتأكيد الموعد'**
  String get acceptAndConfirmTheAppointment;

  /// No description provided for @rejectTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'❌ رفض الطلب'**
  String get rejectTheRequest;

  /// No description provided for @notificationMessageToThePatient.
  ///
  /// In ar, this message translates to:
  /// **'رسالة إشعار للمريض'**
  String get notificationMessageToThePatient;

  /// No description provided for @writeACustomMessageTo.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة مخصصة للمريض…'**
  String get writeACustomMessageTo;

  /// No description provided for @sendApology.
  ///
  /// In ar, this message translates to:
  /// **'إرسال اعتذار 📨'**
  String get sendApology;

  /// No description provided for @liveQueueManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الطابور التفاعلي'**
  String get liveQueueManagement;

  /// No description provided for @liveUpdate2.
  ///
  /// In ar, this message translates to:
  /// **'تحديث مباشر 🟢'**
  String get liveUpdate2;

  /// No description provided for @remainingPatients.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي: {p1} مرضى'**
  String remainingPatients(Object p1);

  /// No description provided for @previewOfAnUpcomingDay.
  ///
  /// In ar, this message translates to:
  /// **'عرض ليوم قادم — إجراءات الطابور متاحة يوم الكشف بس'**
  String get previewOfAnUpcomingDay;

  /// No description provided for @tapEnteredTheClinicNow.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «دخل العيادة الآن» لإدخال المريض التالي'**
  String get tapEnteredTheClinicNow;

  /// No description provided for @currentPatientInsideTicket.
  ///
  /// In ar, this message translates to:
  /// **'🩺 المريض الحالي بالداخل - Ticket #{p1}'**
  String currentPatientInsideTicket(Object p1);

  /// No description provided for @timeSpent.
  ///
  /// In ar, this message translates to:
  /// **'⏱️ الوقت المستغرق:'**
  String get timeSpent;

  /// No description provided for @visitDoneAndLeft.
  ///
  /// In ar, this message translates to:
  /// **'✅ تم الكشف والخروج'**
  String get visitDoneAndLeft;

  /// No description provided for @waitOutsideBackToThe.
  ///
  /// In ar, this message translates to:
  /// **'⏸️ انتظر خارجاً / إعادة للطابور'**
  String get waitOutsideBackToThe;

  /// No description provided for @noOtherPatientsInThe.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى آخرون في الطابور.'**
  String get noOtherPatientsInThe;

  /// No description provided for @nextPatient.
  ///
  /// In ar, this message translates to:
  /// **'المريض التالي #{p1}'**
  String nextPatient(Object p1);

  /// No description provided for @appointment2.
  ///
  /// In ar, this message translates to:
  /// **'الموعد: {p1}'**
  String appointment2(Object p1);

  /// No description provided for @enteredTheClinicNow.
  ///
  /// In ar, this message translates to:
  /// **'🚪 دخل العيادة الآن'**
  String get enteredTheClinicNow;

  /// No description provided for @backToWaiting.
  ///
  /// In ar, this message translates to:
  /// **'↩️ رجوع للانتظار'**
  String get backToWaiting;

  /// No description provided for @absentDidNotShowUp.
  ///
  /// In ar, this message translates to:
  /// **'❌ غائب / لم يحضر'**
  String get absentDidNotShowUp;

  /// No description provided for @waiting.
  ///
  /// In ar, this message translates to:
  /// **'⏳ في الانتظار ({p1})'**
  String waiting(Object p1);

  /// No description provided for @done2.
  ///
  /// In ar, this message translates to:
  /// **'✅ تم الكشف ({p1})'**
  String done2(Object p1);

  /// No description provided for @absentCancelled.
  ///
  /// In ar, this message translates to:
  /// **'🚫 غائب/ملغى ({p1})'**
  String absentCancelled(Object p1);

  /// No description provided for @payAtTheClinic2.
  ///
  /// In ar, this message translates to:
  /// **'الدفع في العيادة 🟡'**
  String get payAtTheClinic2;

  /// No description provided for @appointmentPostponedBy10Minutes.
  ///
  /// In ar, this message translates to:
  /// **'تم تأجيل الموعد 10 دقائق'**
  String get appointmentPostponedBy10Minutes;

  /// No description provided for @appointmentMovedEarlier.
  ///
  /// In ar, this message translates to:
  /// **'تم تقديم الموعد'**
  String get appointmentMovedEarlier;

  /// No description provided for @postponeTheAppointmentBy10.
  ///
  /// In ar, this message translates to:
  /// **'تأجيل الموعد 10 دقائق'**
  String get postponeTheAppointmentBy10;

  /// No description provided for @moveTheAppointmentEarlier.
  ///
  /// In ar, this message translates to:
  /// **'تقديم الموعد'**
  String get moveTheAppointmentEarlier;

  /// No description provided for @markAsAbsent.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل كغائب'**
  String get markAsAbsent;

  /// No description provided for @noPatientsHaveBeenSeen.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى تم كشفهم بعد'**
  String get noPatientsHaveBeenSeen;

  /// No description provided for @noAbsentPatients.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مرضى غائبون'**
  String get noAbsentPatients;

  /// No description provided for @manualWalkInBooking.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حجز يدوي (Walk-in)'**
  String get manualWalkInBooking;

  /// No description provided for @searchByPatientName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم المريض'**
  String get searchByPatientName;

  /// No description provided for @noPatientRegisteredWithThis.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مريض مسجل بهذه البيانات'**
  String get noPatientRegisteredWithThis;

  /// No description provided for @recallAPatientSLast.
  ///
  /// In ar, this message translates to:
  /// **'🔍 استرجاع آخر بيانات مريض'**
  String get recallAPatientSLast;

  /// No description provided for @basicPatientData.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المريض الأساسية'**
  String get basicPatientData;

  /// No description provided for @name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get name;

  /// No description provided for @patientSFullName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المريض الثلاثي'**
  String get patientSFullName;

  /// No description provided for @ageInYears.
  ///
  /// In ar, this message translates to:
  /// **'السن بالسنوات'**
  String get ageInYears;

  /// No description provided for @male.
  ///
  /// In ar, this message translates to:
  /// **'👨 ذكر'**
  String get male;

  /// No description provided for @female.
  ///
  /// In ar, this message translates to:
  /// **'👩 أنثى'**
  String get female;

  /// No description provided for @visitType2.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحضور'**
  String get visitType2;

  /// No description provided for @newVisit.
  ///
  /// In ar, this message translates to:
  /// **'🆕 كشف جديد'**
  String get newVisit;

  /// No description provided for @followUpConsultation.
  ///
  /// In ar, this message translates to:
  /// **'🔄 إعادة / استشارة'**
  String get followUpConsultation;

  /// No description provided for @showTestsScans.
  ///
  /// In ar, this message translates to:
  /// **'🧪 عرض تحاليل / أشعة'**
  String get showTestsScans;

  /// No description provided for @visitPriceEgp.
  ///
  /// In ar, this message translates to:
  /// **'سعر الزيارة (ج.م)'**
  String get visitPriceEgp;

  /// No description provided for @enterTheVisitPrice.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر الزيارة'**
  String get enterTheVisitPrice;

  /// No description provided for @patientSPositionInToday.
  ///
  /// In ar, this message translates to:
  /// **'موقع المريض في طابور اليوم'**
  String get patientSPositionInToday;

  /// No description provided for @expectedTicketNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم التذكرة المتوقع'**
  String get expectedTicketNumber;

  /// No description provided for @expectedEntryTime.
  ///
  /// In ar, this message translates to:
  /// **'⏱️ الوقت المتوقع للدخول'**
  String get expectedEntryTime;

  /// No description provided for @emergencyEntryPriority.
  ///
  /// In ar, this message translates to:
  /// **'حالة طارئة / أولوية دخول ⚠️'**
  String get emergencyEntryPriority;

  /// No description provided for @thePatientMovesUpIn.
  ///
  /// In ar, this message translates to:
  /// **'يتقدم المريض في الطابور ويتحدث رقم التذكرة'**
  String get thePatientMovesUpIn;

  /// No description provided for @cancelAndReset.
  ///
  /// In ar, this message translates to:
  /// **'✖ إلغاء وإعادة تعيين'**
  String get cancelAndReset;

  /// No description provided for @resetDone.
  ///
  /// In ar, this message translates to:
  /// **'تم إعادة التعيين'**
  String get resetDone;

  /// No description provided for @confirmBookingAndIssueTicket.
  ///
  /// In ar, this message translates to:
  /// **'✅ تأكيد الحجز وإصدار التذكرة (#{p1})'**
  String confirmBookingAndIssueTicket(Object p1);

  /// No description provided for @bookedAndTicketIssued.
  ///
  /// In ar, this message translates to:
  /// **'تم الحجز وإصدار التذكرة'**
  String get bookedAndTicketIssued;

  /// No description provided for @ticketNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم التذكرة'**
  String get ticketNumber;

  /// No description provided for @expectedEntry.
  ///
  /// In ar, this message translates to:
  /// **'الدخول المتوقع ~{p1}{p2}'**
  String expectedEntry(Object p1, Object p2);

  /// No description provided for @bookAnotherPatient.
  ///
  /// In ar, this message translates to:
  /// **'➕ حجز مريض آخر'**
  String get bookAnotherPatient;

  /// No description provided for @now.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {p1} دقيقة'**
  String minutesAgo(Object p1);

  /// No description provided for @hoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {p1} ساعة'**
  String hoursAgo(Object p1);

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'منذ {p1} يوم'**
  String daysAgo(Object p1);

  /// No description provided for @fileSizeIsLargerThan.
  ///
  /// In ar, this message translates to:
  /// **'حجم الملف أكبر من 5 ميجابايت'**
  String get fileSizeIsLargerThan;

  /// No description provided for @imageSizeIsLargerThan.
  ///
  /// In ar, this message translates to:
  /// **'حجم الصورة أكبر من 5 ميجابايت'**
  String get imageSizeIsLargerThan;

  /// No description provided for @couldNotPickTheImage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر اختيار الصورة'**
  String get couldNotPickTheImage;

  /// No description provided for @couldNotPickTheFile.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر اختيار الملف'**
  String get couldNotPickTheFile;

  /// No description provided for @couldNotLoadTheNotifications.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل التنبيهات'**
  String get couldNotLoadTheNotifications;

  /// No description provided for @allNotificationsMarkedAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديد كل التنبيهات كمقروءة'**
  String get allNotificationsMarkedAsRead;

  /// No description provided for @actionDone.
  ///
  /// In ar, this message translates to:
  /// **'تم تنفيذ الإجراء'**
  String get actionDone;

  /// No description provided for @offerDeclined.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض العرض'**
  String get offerDeclined;

  /// No description provided for @offerDeclinedAndPassedTo.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض العرض وتحويله للي بعده'**
  String get offerDeclinedAndPassedTo;

  /// No description provided for @thisAccountIsNotAuthorized.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب غير مصرّح له بدخول لوحة الأدمن.'**
  String get thisAccountIsNotAuthorized;

  /// No description provided for @couldNotSignInPlease.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول. حاول مرة أخرى.'**
  String get couldNotSignInPlease;

  /// No description provided for @checkYourInternetConnectionAnd.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال بالإنترنت وحاول مرة أخرى.'**
  String get checkYourInternetConnectionAnd;

  /// No description provided for @tooManyAttemptsWaitA.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.'**
  String get tooManyAttemptsWaitA;

  /// No description provided for @enterAValidEmailAddress.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدًا إلكترونيًا صحيحًا.'**
  String get enterAValidEmailAddress;

  /// No description provided for @theEmailOrPasswordIs.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة.'**
  String get theEmailOrPasswordIs;

  /// No description provided for @couldNotVerifyAdminPermission.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحقق من صلاحية الأدمن. حاول مرة أخرى.'**
  String get couldNotVerifyAdminPermission;

  /// No description provided for @signOutDidNotComplete.
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل تسجيل الخروج، والحساب ما زال مسجّلًا على هذا المتصفح. اضغط «إعادة محاولة تسجيل الخروج».'**
  String get signOutDidNotComplete;

  /// No description provided for @couldNotLoadTheRequests2.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الطلبات. حاول مرة أخرى.'**
  String get couldNotLoadTheRequests2;

  /// No description provided for @theDoctorWasApproved.
  ///
  /// In ar, this message translates to:
  /// **'تمت الموافقة على الدكتور.'**
  String get theDoctorWasApproved;

  /// No description provided for @approvalFailedPleaseTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم الموافقة. حاول مرة أخرى.'**
  String get approvalFailedPleaseTryAgain;

  /// No description provided for @theRejectionReasonMustBe.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون سبب الرفض أقل من 300 حرف.'**
  String get theRejectionReasonMustBe;

  /// No description provided for @theRequestWasRejectedAnd.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب وحفظ السبب.'**
  String get theRequestWasRejectedAnd;

  /// No description provided for @rejectionFailedPleaseTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم الرفض. حاول مرة أخرى.'**
  String get rejectionFailedPleaseTryAgain;

  /// No description provided for @theSuspensionReasonMustBe.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون سبب الإيقاف أقل من 300 حرف.'**
  String get theSuspensionReasonMustBe;

  /// No description provided for @theDoctorAccountWasSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حساب الدكتور.'**
  String get theDoctorAccountWasSuspended;

  /// No description provided for @suspensionFailedPleaseTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم الإيقاف. حاول مرة أخرى.'**
  String get suspensionFailedPleaseTryAgain;

  /// No description provided for @theDoctorWasReactivated.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة تفعيل الدكتور.'**
  String get theDoctorWasReactivated;

  /// No description provided for @adminSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دخول الأدمن'**
  String get adminSignIn;

  /// No description provided for @enterTheEmailAndPassword.
  ///
  /// In ar, this message translates to:
  /// **'اكتب البريد وكلمة المرور'**
  String get enterTheEmailAndPassword;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @retrySignOut.
  ///
  /// In ar, this message translates to:
  /// **'إعادة محاولة تسجيل الخروج'**
  String get retrySignOut;

  /// No description provided for @registrationNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد'**
  String get registrationNumber;

  /// No description provided for @syndicateCard2.
  ///
  /// In ar, this message translates to:
  /// **'كارنيه النقابة'**
  String get syndicateCard2;

  /// No description provided for @suspensionReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإيقاف'**
  String get suspensionReason;

  /// No description provided for @rejectionReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get rejectionReason;

  /// No description provided for @suspensionReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'سبب الإيقاف (مطلوب)'**
  String get suspensionReasonRequired;

  /// No description provided for @rejectionReasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض (مطلوب)'**
  String get rejectionReasonRequired;

  /// No description provided for @writeTheReasonForSuspending.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب إيقاف الحساب، وسيظهر للدكتور'**
  String get writeTheReasonForSuspending;

  /// No description provided for @writeWhatTheDoctorNeeds.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما يحتاج الدكتور إلى تصحيحه'**
  String get writeWhatTheDoctorNeeds;

  /// No description provided for @pleaseWriteTheReasonFirst.
  ///
  /// In ar, this message translates to:
  /// **'يُرجى كتابة السبب أولًا.'**
  String get pleaseWriteTheReasonFirst;

  /// No description provided for @confirmSuspension.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإيقاف'**
  String get confirmSuspension;

  /// No description provided for @confirmRejection.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الرفض'**
  String get confirmRejection;

  /// No description provided for @suspendAccount.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الحساب'**
  String get suspendAccount;

  /// No description provided for @reactivate.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التفعيل'**
  String get reactivate;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @approveAfterReview.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة بعد المراجعة'**
  String get approveAfterReview;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get approve;

  /// No description provided for @notProvided.
  ///
  /// In ar, this message translates to:
  /// **'غير مذكور'**
  String get notProvided;

  /// No description provided for @noCardImageToShow.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صورة كارنيه لعرضها'**
  String get noCardImageToShow;

  /// No description provided for @couldNotShowTheCard.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض صورة الكارنيه'**
  String get couldNotShowTheCard;

  /// No description provided for @loadingTheImage.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل الصورة...'**
  String get loadingTheImage;

  /// No description provided for @tapToZoom.
  ///
  /// In ar, this message translates to:
  /// **'اضغط للتكبير'**
  String get tapToZoom;

  /// No description provided for @couldNotShowTheImage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر عرض الصورة'**
  String get couldNotShowTheImage;

  /// No description provided for @underReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get underReview;

  /// No description provided for @approved.
  ///
  /// In ar, this message translates to:
  /// **'المقبولون'**
  String get approved;

  /// No description provided for @suspended.
  ///
  /// In ar, this message translates to:
  /// **'الموقوفون'**
  String get suspended;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'المرفوضون'**
  String get rejected;

  /// No description provided for @doctorRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الأطباء'**
  String get doctorRequests;

  /// No description provided for @couldNotLoadTheRequests3.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الطلبات.'**
  String get couldNotLoadTheRequests3;

  /// No description provided for @searchByNameEmailOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو البريد الإلكتروني أو التخصص'**
  String get searchByNameEmailOr;

  /// No description provided for @clearSearch.
  ///
  /// In ar, this message translates to:
  /// **'مسح البحث'**
  String get clearSearch;

  /// No description provided for @filterBySpecialty.
  ///
  /// In ar, this message translates to:
  /// **'تصفية حسب التخصص'**
  String get filterBySpecialty;

  /// No description provided for @clearFilter.
  ///
  /// In ar, this message translates to:
  /// **'مسح التصفية'**
  String get clearFilter;

  /// No description provided for @results.
  ///
  /// In ar, this message translates to:
  /// **'{p1} نتيجة'**
  String results(Object p1);

  /// No description provided for @noRequestsUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات قيد المراجعة.'**
  String get noRequestsUnderReview;

  /// No description provided for @noApprovedDoctorsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أطباء مقبولون بعد.'**
  String get noApprovedDoctorsYet;

  /// No description provided for @noSuspendedDoctors.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أطباء موقوفون.'**
  String get noSuspendedDoctors;

  /// No description provided for @noRejectedRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات مرفوضة.'**
  String get noRejectedRequests;

  /// No description provided for @noResultsMatchTheSearch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة للبحث.'**
  String get noResultsMatchTheSearch;

  /// No description provided for @specialtyNotProvided.
  ///
  /// In ar, this message translates to:
  /// **'التخصص غير مذكور'**
  String get specialtyNotProvided;

  /// No description provided for @approved2.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get approved2;

  /// No description provided for @rejected2.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get rejected2;

  /// No description provided for @suspended2.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get suspended2;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @appointments.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد'**
  String get appointments;

  /// No description provided for @paymobPayments.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعات Paymob'**
  String get paymobPayments;

  /// No description provided for @arrivals.
  ///
  /// In ar, this message translates to:
  /// **'الوصول'**
  String get arrivals;

  /// No description provided for @clinicAndAssistantNotifications.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات العيادة والمساعد'**
  String get clinicAndAssistantNotifications;

  /// No description provided for @youHaveNewNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لديك {p1} تنبيهات جديدة'**
  String youHaveNewNotifications(Object p1);

  /// No description provided for @noNewNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تنبيهات جديدة'**
  String get noNewNotifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get markAllAsRead;

  /// No description provided for @noNotificationsHere.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تنبيهات هنا'**
  String get noNotificationsHere;

  /// No description provided for @weWillTellYouAs.
  ///
  /// In ar, this message translates to:
  /// **'سنخبرك فور وصول أي جديد.'**
  String get weWillTellYouAs;

  /// No description provided for @doctorNotifications.
  ///
  /// In ar, this message translates to:
  /// **'تنبيهات الطبيب'**
  String get doctorNotifications;

  /// No description provided for @noNotificationsRightNow.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تنبيهات حاليًا'**
  String get noNotificationsRightNow;

  /// No description provided for @alertsAndNotifications.
  ///
  /// In ar, this message translates to:
  /// **'التنبيهات والإشعارات'**
  String get alertsAndNotifications;

  /// No description provided for @unreadNotifications.
  ///
  /// In ar, this message translates to:
  /// **'{p1} تنبيهات غير مقروءة'**
  String unreadNotifications(Object p1);

  /// No description provided for @waitlist.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار'**
  String get waitlist;

  /// No description provided for @ePrescription.
  ///
  /// In ar, this message translates to:
  /// **'الروشتة الإلكترونية'**
  String get ePrescription;

  /// No description provided for @thePrescriptionIsNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'الروشتة لسه مش متاحة على جهازك. اتأكد إن النت شغال واضغط إعادة المحاولة.'**
  String get thePrescriptionIsNotAvailable;

  /// No description provided for @noMedicinesWereAdded.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة أدوية.'**
  String get noMedicinesWereAdded;

  /// No description provided for @ePrescription2.
  ///
  /// In ar, this message translates to:
  /// **'روشتة إلكترونية'**
  String get ePrescription2;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @reviews.
  ///
  /// In ar, this message translates to:
  /// **'⭐ {p1} ({p2} تقييم)'**
  String reviews(Object p1, Object p2);

  /// No description provided for @waitMinutes.
  ///
  /// In ar, this message translates to:
  /// **'🕒 انتظار {p1} دقيقة'**
  String waitMinutes(Object p1);

  /// No description provided for @done3.
  ///
  /// In ar, this message translates to:
  /// **'تمت الخدمة ✅'**
  String get done3;

  /// No description provided for @insideNow.
  ///
  /// In ar, this message translates to:
  /// **'بالداخل الآن 🩺'**
  String get insideNow;

  /// No description provided for @nextPatient2.
  ///
  /// In ar, this message translates to:
  /// **'المريض التالي ⏳'**
  String get nextPatient2;

  /// No description provided for @absent.
  ///
  /// In ar, this message translates to:
  /// **'غائب'**
  String get absent;

  /// No description provided for @waiting2.
  ///
  /// In ar, this message translates to:
  /// **'في الانتظار'**
  String get waiting2;

  /// No description provided for @you.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get you;

  /// No description provided for @sentOn.
  ///
  /// In ar, this message translates to:
  /// **'تم الإرسال'**
  String get sentOn;

  /// No description provided for @prioritySuffix.
  ///
  /// In ar, this message translates to:
  /// **' · أولوية ⚠️'**
  String get prioritySuffix;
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
