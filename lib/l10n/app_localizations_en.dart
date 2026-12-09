// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tabibak';

  @override
  String get login => 'Login';

  @override
  String get next => 'Next';

  @override
  String get retry => 'Retry';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get authSuspended => 'Your account has been suspended by the administration.';

  @override
  String get authRejected => 'Your join request was rejected.';

  @override
  String authReasonLine(String head, String reason) {
    return '${head}\nReason: ${reason}';
  }

  @override
  String get errUserNotFound => 'No account exists with this email';

  @override
  String get errWrongCredentials => 'Incorrect email or password';

  @override
  String get errEmailInUse => 'This email is already registered';

  @override
  String get errDifferentCredential => 'This email is registered with a different sign-in method';

  @override
  String get errWeakPassword => 'The password is too weak';

  @override
  String get errInvalidEmail => 'The email address is not valid';

  @override
  String get errUserDisabled => 'This account has been disabled';

  @override
  String get errOperationNotAllowed => 'This sign-in method is not enabled right now';

  @override
  String get errNoInternet => 'No internet connection';

  @override
  String get errTooManyRequests => 'Too many attempts, please wait a moment';

  @override
  String get errGeneric => 'Something went wrong, please try again';

  @override
  String get errLoginFailed => 'Could not sign in';

  @override
  String get errRegistrationIncomplete => 'This account\'s registration was not completed. Contact the app team to review the account.';

  @override
  String get errNoAccountForEmail => 'No account is registered with this email. Please create a new account first.';

  @override
  String get errPendingReview => 'Your account is still under review by the administration.';

  @override
  String get errGoogleLogin => 'An error occurred while signing in with Google, please try again';

  @override
  String get errFacebookLoginFailed => 'Could not sign in with Facebook, please try again';

  @override
  String get errNoAccountForSocial => 'No account is registered with this account. Please create a new account first.';

  @override
  String get errFacebookLogin => 'An error occurred while signing in with Facebook, please try again';

  @override
  String get errCreateAccount => 'Could not create the account';

  @override
  String get errUploadSyndicateCard => 'Please upload the syndicate card';

  @override
  String get errInviteLinkOrEmailUsed => 'Could not link your account to the invitation, or the email is used by another account';

  @override
  String get errEmailUsedByOther => 'This email is used by another account';

  @override
  String get errRegister => 'An error occurred while registering, please try again';

  @override
  String get errAccountExistsLogin => 'This account is already registered. Please sign in.';

  @override
  String get errGoogleConnect => 'An error occurred while connecting to your Google account';

  @override
  String get errFacebookConnect => 'An error occurred while connecting to your Facebook account';

  @override
  String get errGoogleSessionExpired => 'Your Google session expired, please try again';

  @override
  String get errRegisterSessionExpired => 'The registration session expired, please start again';

  @override
  String get errAccountExists => 'This account is already registered';

  @override
  String get errCompleteRegistration => 'An error occurred while completing registration, please try again';

  @override
  String get errCreatedButFailedSocial => 'The account was created but an error occurred after saving. Try signing in with the same sign-in method.';

  @override
  String get errCreatedButFailedEmail => 'The account was created but an error occurred after saving. Try signing in with the same email.';

  @override
  String errCleanupFailed(String baseMessage) {
    return '${baseMessage}\nCould not cancel the incomplete registration automatically. Contact the app team to review the account.';
  }

  @override
  String get errNotInvited => 'This email was not invited by a doctor. Ask the doctor to send an invitation to this same email first.';

  @override
  String get errLogoutFailed => 'Could not sign out. Check your connection and try again.';

  @override
  String get errLogoutLocalWipeFailed => 'You were signed out but the session data could not be cleared from the device.';

  @override
  String get pickAccountTypeFirst => 'Please choose an account type first';

  @override
  String get accountTypeTitle => 'How will you use Tabibak?';

  @override
  String get accountTypeSubtitle => 'Choose your account type to get started.';

  @override
  String get rolePatient => 'Patient';

  @override
  String get rolePatientDesc => 'Manage your health record, book appointments, and stay in touch with your medical team.';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get roleDoctorDesc => 'View patient files, manage appointments, and coordinate care within the network.';

  @override
  String get roleAssistant => 'Assistant';

  @override
  String get roleAssistantDesc => 'Manage the clinic queue, take walk-in bookings, and organize the doctor\'s daily schedule.';

  @override
  String get linkResent => 'The link was sent again';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailSentTo(String email) {
    return 'We sent a password reset link to\n${email}';
  }

  @override
  String get checkEmailInstructions => 'Open the link, enter your new password, then come back and sign in.\nAlso check your spam folder.';

  @override
  String get resendLink => 'Resend link';

  @override
  String resendAfter(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get backToLogin => 'Back to login';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordDesc => 'No worries. Enter the email linked to your account and we will send you a link to reset your password.';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get sendLink => 'Send link';

  @override
  String get rememberedPassword => 'Remembered your password? ';

  @override
  String get rememberMeRequired => 'Please check "Remember me" first to sign in';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get accountUnderReview => 'Your account is still under review';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createAccount => 'Create account';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get requestSentTitle => 'Your request was sent';

  @override
  String get requestSentBody => 'We will review your details and syndicate card, and your account will be activated within 24 hours.';

  @override
  String get ok => 'OK';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter your name';

  @override
  String get age => 'Age';

  @override
  String get ageHint => 'Enter your age';

  @override
  String get ageInvalid => 'Enter a valid age';

  @override
  String get gender => 'Gender';

  @override
  String get genderHint => 'Select gender';

  @override
  String get genderRequired => 'Please select a gender';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmPasswordHint => 'Re-enter your password';

  @override
  String get passwordsMismatch => 'Passwords do not match';

  @override
  String get assistantInviteOnly => 'Assistants can only register by invitation: use the same email the doctor sent the invitation to.';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get professionalInfo => 'Professional information';

  @override
  String get specialty => 'Specialty';

  @override
  String get specialtyHint => 'Select specialty';

  @override
  String get specialtyRequired => 'Please select a specialty';

  @override
  String get degree => 'Academic degree';

  @override
  String get degreeHint => 'Select academic degree';

  @override
  String get degreeRequired => 'Please select an academic degree';

  @override
  String get licenseNumber => 'Syndicate license number';

  @override
  String get licenseNumberHint => 'Example: 129845';

  @override
  String get experienceYears => 'Years of experience';

  @override
  String get experienceYearsHint => 'Enter number of years';

  @override
  String get doctorReviewNote => 'Doctor accounts are reviewed before activation. We verify the license number and syndicate card, which usually takes 24 hours.';

  @override
  String get syndicateCard => 'Syndicate card';

  @override
  String get noFileSelected => 'No file selected (image or PDF, 5 MB max)';

  @override
  String get upload => 'Upload';

  @override
  String get syndicateCardRequired => 'Please upload the syndicate card';

  @override
  String get iAgreeTo => 'I agree to ';

  @override
  String get termsAndConditions => 'Terms and conditions';

  @override
  String get termsRequired => 'Please agree to the terms and conditions';

  @override
  String get sessionCheckFailed => 'Could not verify the session right now';

  @override
  String get terms1Title => '1. Account registration';

  @override
  String get terms1Body => 'Accurate and complete information must be provided when creating an account. The user is responsible for keeping their account data confidential.';

  @override
  String get terms2Title => '2. User responsibilities';

  @override
  String get terms2Body => 'Tabibak must be used responsibly. Providing false information or misusing the app is prohibited.';

  @override
  String get terms3Title => '3. Medical disclaimer';

  @override
  String get terms3Body => 'Tabibak is designed to make communication between patients and healthcare workers easier. It is not a substitute for emergency medical services or specialist medical advice.';

  @override
  String get terms4Title => '4. Doctor responsibilities';

  @override
  String get terms4Body => 'Doctors must provide accurate professional information and valid credentials. Doctor accounts may require verification before activation.';

  @override
  String get terms5Title => '5. Account approval';

  @override
  String get terms5Body => 'Some accounts may require administrative review before all app features become available.';

  @override
  String get terms6Title => '6. Account suspension';

  @override
  String get terms6Body => 'Tabibak reserves the right to restrict or suspend accounts that violate these terms.';

  @override
  String get terms7Title => '7. Changes to the terms';

  @override
  String get terms7Body => 'We may update these terms when needed. Continued use of the app counts as acceptance of the updated terms.';

  @override
  String get termsReadCarefully => 'Please read carefully';

  @override
  String get termsIntro => 'The following terms explain the rules for using Tabibak.';

  @override
  String get termsGuide => 'Your guide to using Tabibak safely and responsibly.';

  @override
  String get termsWelcome => 'Welcome to Tabibak! By creating an account or using the app, you agree to be bound by these terms and conditions.';

  @override
  String get termsAcknowledge => 'By using Tabibak, you acknowledge that you have read and agreed to these terms and conditions.';

  @override
  String get backToSignup => 'Back to sign up';

  @override
  String get errLocalWipeRetry => 'Could not clear the session data from the device, please try again.';

  @override
  String get errSignOutRetry => 'Could not sign out of the account, please try again.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String passwordMinLength(int min) {
    return 'Password must be at least ${min} characters';
  }

  @override
  String get invalidPhone10 => 'Invalid number (10 digits starting with 1)';

  @override
  String get nationalId14 => 'The national ID must be 14 digits';

  @override
  String get enterFullName => 'Enter at least first and last name';

  @override
  String get enterValidAge => 'Enter a valid age';

  @override
  String get enterCode6 => 'Enter the 6-digit code';

  @override
  String get enterValidPrice => 'Enter a valid price';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get enterLicense => 'Please enter the license number';

  @override
  String get enterValidLicense => 'Enter a valid license number';
}
