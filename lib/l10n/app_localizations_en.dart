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
  String get authSuspended =>
      'Your account has been suspended by the administration.';

  @override
  String get authRejected => 'Your join request was rejected.';

  @override
  String authReasonLine(String head, String reason) {
    return '$head\nReason: $reason';
  }

  @override
  String get errUserNotFound => 'No account exists with this email';

  @override
  String get errWrongCredentials => 'Incorrect email or password';

  @override
  String get errEmailInUse => 'This email is already registered';

  @override
  String get errDifferentCredential =>
      'This email is registered with a different sign-in method';

  @override
  String get errWeakPassword => 'The password is too weak';

  @override
  String get errInvalidEmail => 'The email address is not valid';

  @override
  String get errUserDisabled => 'This account has been disabled';

  @override
  String get errOperationNotAllowed =>
      'This sign-in method is not enabled right now';

  @override
  String get errNoInternet => 'No internet connection';

  @override
  String get errTooManyRequests => 'Too many attempts, please wait a moment';

  @override
  String get errGeneric => 'Something went wrong, please try again';

  @override
  String get errLoginFailed => 'Could not sign in';

  @override
  String get errRegistrationIncomplete =>
      'This account\'s registration was not completed. Contact the app team to review the account.';

  @override
  String get errNoAccountForEmail =>
      'No account is registered with this email. Please create a new account first.';

  @override
  String get errPendingReview =>
      'Your account is still under review by the administration.';

  @override
  String get errGoogleLogin =>
      'An error occurred while signing in with Google, please try again';

  @override
  String get errFacebookLoginFailed =>
      'Could not sign in with Facebook, please try again';

  @override
  String get errNoAccountForSocial =>
      'No account is registered with this account. Please create a new account first.';

  @override
  String get errFacebookLogin =>
      'An error occurred while signing in with Facebook, please try again';

  @override
  String get errCreateAccount => 'Could not create the account';

  @override
  String get errUploadSyndicateCard => 'Please upload the syndicate card';

  @override
  String get errInviteLinkOrEmailUsed =>
      'Could not link your account to the invitation, or the email is used by another account';

  @override
  String get errEmailUsedByOther => 'This email is used by another account';

  @override
  String get errRegister =>
      'An error occurred while registering, please try again';

  @override
  String get errAccountExistsLogin =>
      'This account is already registered. Please sign in.';

  @override
  String get errGoogleConnect =>
      'An error occurred while connecting to your Google account';

  @override
  String get errFacebookConnect =>
      'An error occurred while connecting to your Facebook account';

  @override
  String get errGoogleSessionExpired =>
      'Your Google session expired, please try again';

  @override
  String get errRegisterSessionExpired =>
      'The registration session expired, please start again';

  @override
  String get errAccountExists => 'This account is already registered';

  @override
  String get errCompleteRegistration =>
      'An error occurred while completing registration, please try again';

  @override
  String get errCreatedButFailedSocial =>
      'The account was created but an error occurred after saving. Try signing in with the same sign-in method.';

  @override
  String get errCreatedButFailedEmail =>
      'The account was created but an error occurred after saving. Try signing in with the same email.';

  @override
  String errCleanupFailed(String baseMessage) {
    return '$baseMessage\nCould not cancel the incomplete registration automatically. Contact the app team to review the account.';
  }

  @override
  String get errNotInvited =>
      'This email was not invited by a doctor. Ask the doctor to send an invitation to this same email first.';

  @override
  String get errLogoutFailed =>
      'Could not sign out. Check your connection and try again.';

  @override
  String get errLogoutLocalWipeFailed =>
      'You were signed out but the session data could not be cleared from the device.';

  @override
  String get pickAccountTypeFirst => 'Please choose an account type first';

  @override
  String get accountTypeTitle => 'How will you use Tabibak?';

  @override
  String get accountTypeSubtitle => 'Choose your account type to get started.';

  @override
  String get rolePatient => 'Patient';

  @override
  String get rolePatientDesc =>
      'Manage your health record, book appointments, and stay in touch with your medical team.';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get roleDoctorDesc =>
      'View patient files, manage appointments, and coordinate care within the network.';

  @override
  String get roleAssistant => 'Assistant';

  @override
  String get roleAssistantDesc =>
      'Manage the clinic queue, take walk-in bookings, and organize the doctor\'s daily schedule.';

  @override
  String get linkResent => 'The link was sent again';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailSentTo(String email) {
    return 'We sent a password reset link to\n$email';
  }

  @override
  String get checkEmailInstructions =>
      'Open the link, enter your new password, then come back and sign in.\nAlso check your spam folder.';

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
  String get forgotPasswordDesc =>
      'No worries. Enter the email linked to your account and we will send you a link to reset your password.';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'Enter your email';

  @override
  String get sendLink => 'Send link';

  @override
  String get rememberedPassword => 'Remembered your password? ';

  @override
  String get rememberMeRequired =>
      'Please check \"Remember me\" first to sign in';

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
  String get requestSentBody =>
      'We will review your details and syndicate card, and your account will be activated within 24 hours.';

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
  String get assistantInviteOnly =>
      'Assistants can only register by invitation: use the same email the doctor sent the invitation to.';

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
  String get doctorReviewNote =>
      'Doctor accounts are reviewed before activation. We verify the license number and syndicate card, which usually takes 24 hours.';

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
  String get terms1Body =>
      'Accurate and complete information must be provided when creating an account. The user is responsible for keeping their account data confidential.';

  @override
  String get terms2Title => '2. User responsibilities';

  @override
  String get terms2Body =>
      'Tabibak must be used responsibly. Providing false information or misusing the app is prohibited.';

  @override
  String get terms3Title => '3. Medical disclaimer';

  @override
  String get terms3Body =>
      'Tabibak is designed to make communication between patients and healthcare workers easier. It is not a substitute for emergency medical services or specialist medical advice.';

  @override
  String get terms4Title => '4. Doctor responsibilities';

  @override
  String get terms4Body =>
      'Doctors must provide accurate professional information and valid credentials. Doctor accounts may require verification before activation.';

  @override
  String get terms5Title => '5. Account approval';

  @override
  String get terms5Body =>
      'Some accounts may require administrative review before all app features become available.';

  @override
  String get terms6Title => '6. Account suspension';

  @override
  String get terms6Body =>
      'Tabibak reserves the right to restrict or suspend accounts that violate these terms.';

  @override
  String get terms7Title => '7. Changes to the terms';

  @override
  String get terms7Body =>
      'We may update these terms when needed. Continued use of the app counts as acceptance of the updated terms.';

  @override
  String get termsReadCarefully => 'Please read carefully';

  @override
  String get termsIntro =>
      'The following terms explain the rules for using Tabibak.';

  @override
  String get termsGuide =>
      'Your guide to using Tabibak safely and responsibly.';

  @override
  String get termsWelcome =>
      'Welcome to Tabibak! By creating an account or using the app, you agree to be bound by these terms and conditions.';

  @override
  String get termsAcknowledge =>
      'By using Tabibak, you acknowledge that you have read and agreed to these terms and conditions.';

  @override
  String get backToSignup => 'Back to sign up';

  @override
  String get errLocalWipeRetry =>
      'Could not clear the session data from the device, please try again.';

  @override
  String get errSignOutRetry =>
      'Could not sign out of the account, please try again.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String passwordMinLength(int min) {
    return 'Password must be at least $min characters';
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

  @override
  String get chooseASuitableDay => 'Choose a suitable day';

  @override
  String get visitType => 'Visit type';

  @override
  String get theClinicIsTemporarilyClosed =>
      'The clinic is temporarily closed. Booking will reopen when the doctor reopens it';

  @override
  String get bookANewAppointment => 'Book a new appointment';

  @override
  String get noAppointmentsAvailableToBook =>
      'No appointments available to book';

  @override
  String get theDoctorHasNotPublished =>
      'The doctor has not published a schedule yet. Try again later.';

  @override
  String get availableTimes => 'Available times';

  @override
  String get noTimesAvailableOnThis => 'No times available on this day';

  @override
  String get pickAnotherDayOrCheck =>
      'Pick another day or check the doctor\'s schedule.';

  @override
  String get available => 'Available';

  @override
  String get selected => 'Selected';

  @override
  String get booked => 'Booked';

  @override
  String get clinicTemporarilyClosed => 'Clinic temporarily closed';

  @override
  String get theDoctorHasTemporarilyClosed =>
      'The doctor has temporarily closed booking, so new bookings and joining the waitlist are unavailable right now. Your confirmed appointments stay as they are, and the current waitlist is not affected.';

  @override
  String get isTheTimeYouWant =>
      'Is the time you want full? Join the smart waitlist';

  @override
  String get weWillSendYouAn =>
      'We will send you an instant notification as soon as any patient cancels, to confirm your spot automatically.';

  @override
  String get youJoinedTheSmartWaitlist =>
      'You joined the smart waitlist and it was saved in My appointments';

  @override
  String get joinTheSmartWaitlist => 'Join the smart waitlist';

  @override
  String get clinicVisit => 'Clinic visit';

  @override
  String get payOnline => 'Pay online';

  @override
  String get payAtTheClinic => 'Pay at the clinic';

  @override
  String get selectedTime => 'Selected time';

  @override
  String get notSelectedYet => 'Not selected yet';

  @override
  String get total => 'Total';

  @override
  String egp(Object p1) {
    return '$p1 EGP';
  }

  @override
  String get theBookingRequestWasSent =>
      'The booking request was sent to the clinic, and you will get a confirmation notification';

  @override
  String get thisTimeHasPassedChoose =>
      'This time has passed, choose another time';

  @override
  String get chooseATimeToContinue => 'Choose a time to continue';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get confirmBookingAndGoTo => 'Confirm booking and go to payment';

  @override
  String get viewMyAppointments => 'View my appointments';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get doctorProfile => 'Doctor profile';

  @override
  String get consultationFee => 'Consultation fee';

  @override
  String get arriveBeforeTheAppointment => 'Arrive before the appointment';

  @override
  String get s15Minutes => '15 minutes';

  @override
  String get experience => 'Experience';

  @override
  String years(Object p1) {
    return '$p1+ years';
  }

  @override
  String get patients => 'Patients';

  @override
  String patients2(Object p1) {
    return '$p1+ patients';
  }

  @override
  String get aboutTheDoctor => 'About the doctor';

  @override
  String get addressAndClinic => 'Address and clinic';

  @override
  String get doctorBio => 'Doctor bio';

  @override
  String get servicesOffered => 'Services offered';

  @override
  String get clinicAddress => 'Clinic address';

  @override
  String get workingHours => 'Working hours';

  @override
  String get visit => ' / visit';

  @override
  String get bookAVisitNow => '📅 Book a visit now';

  @override
  String get governorate => 'Governorate';

  @override
  String get allGovernorates => 'All governorates';

  @override
  String get allSpecialties => 'All specialties';

  @override
  String get doctorsAndClinicsDirectory => 'Doctors and clinics directory';

  @override
  String get anUnexpectedErrorOccurred => 'An unexpected error occurred';

  @override
  String foundDoctors(Object p1) {
    return 'Found $p1 doctors';
  }

  @override
  String get searchByDoctorHospitalOr =>
      'Search by doctor, hospital, or area...';

  @override
  String expectedWaitMinutes(Object p1) {
    return 'Expected wait: $p1 minutes';
  }

  @override
  String get nearYou => '(near you)';

  @override
  String km(Object p1) {
    return '($p1 km)';
  }

  @override
  String feeEgp(Object p1) {
    return 'Fee: $p1 EGP';
  }

  @override
  String get details => 'Details';

  @override
  String get bookNow => 'Book now';

  @override
  String get noMatchingResultsTryChanging =>
      'No matching results, try changing the filters';

  @override
  String get couldNotDisplayTheFile => 'Could not display the file';

  @override
  String get illustrativeDocumentPreview => 'Illustrative document preview';

  @override
  String get close => 'Close';

  @override
  String get liveUpdate => 'Live update';

  @override
  String get yourNumber => 'Your number';

  @override
  String nowServing(Object p1) {
    return 'Now serving: $p1';
  }

  @override
  String get waitingRoomOrder => 'Waiting room order';

  @override
  String get upcomingAppointments => 'Upcoming appointments';

  @override
  String get activeWaitlist => 'Active waitlist';

  @override
  String get pastCancelledAppointments => 'Past / cancelled appointments';

  @override
  String upcomingAppointments2(Object p1) {
    return 'Upcoming appointments ($p1)';
  }

  @override
  String activeWaitlist2(Object p1) {
    return 'Active waitlist ($p1)';
  }

  @override
  String pastCancelledAppointments2(Object p1) {
    return 'Past / cancelled appointments ($p1)';
  }

  @override
  String get noUpcomingAppointments => 'No upcoming appointments';

  @override
  String get bookYourFirstVisitWith =>
      'Book your first visit with the best doctors near you.';

  @override
  String get noActiveWaitlists => 'No active waitlists';

  @override
  String get whenADoctorSTimes =>
      'When a doctor\'s times are full, join the waitlist and we will tell you as soon as a time opens.';

  @override
  String get weWillNotifyYouAs =>
      'We will notify you as soon as a time opens, and you have 10 minutes to confirm before it goes to the next patient.';

  @override
  String get noPastOrCancelledAppointments =>
      'No past or cancelled appointments';

  @override
  String get allYourPastAndCancelled =>
      'All your past and cancelled appointments will appear here.';

  @override
  String get requestedDate => 'Requested date';

  @override
  String get status => 'Status';

  @override
  String get bookAndPayNow => 'Book and pay now';

  @override
  String get leaveTheWaitlist => 'Leave the waitlist';

  @override
  String get noTimeIsAvailableRight =>
      'No time is available right now, we will keep you posted as soon as one opens';

  @override
  String get leaveTheWaitlist2 => 'Leave the waitlist?';

  @override
  String get youWillLoseYourCurrent =>
      'You will lose your current place in the list.';

  @override
  String get back => 'Back';

  @override
  String get confirm => 'Confirm';

  @override
  String get myAppointmentsAndWaitlist => 'My appointments and waitlist';

  @override
  String get cancelAppointment => 'Cancel appointment';

  @override
  String doYouWantToCancel(Object p1) {
    return 'Do you want to cancel your appointment with $p1?';
  }

  @override
  String get medicalSpecialties => 'Medical specialties';

  @override
  String get topRatedDoctors => 'Top rated doctors';

  @override
  String get noMatchingDoctors => 'No matching doctors';

  @override
  String get welcome => 'Welcome 👋';

  @override
  String welcome2(Object p1) {
    return 'Welcome, $p1 👋';
  }

  @override
  String get howAreYouFeelingToday => 'How are you feeling today?';

  @override
  String get notifications => 'Notifications';

  @override
  String get searchForADoctorSpecialty =>
      'Search for a doctor, specialty, or clinic...';

  @override
  String get filter => 'Filter';

  @override
  String get bookYourVisitOnlineEasily => 'Book your visit online easily 🩺';

  @override
  String get moreThan5000DoctorsAcross => 'More than 5000 doctors across Egypt';

  @override
  String get bookYourVisitEasily => 'Book your visit easily 🩺';

  @override
  String get chooseYourDoctorAndTime =>
      'Choose your doctor and time from the app in minutes';

  @override
  String get trackingYourHealthIsEasier => 'Tracking your health is easier 🧪';

  @override
  String get keepYourTestsAndScans =>
      'Keep your tests and scans in your medical record';

  @override
  String get viewAll => 'View all ›';

  @override
  String str(Object p1, Object p2) {
    return '$p1, $p2';
  }

  @override
  String get bookAnAppointment => 'Book an appointment';

  @override
  String get medicalRecordAndTests => 'Medical record and tests';

  @override
  String get search => 'Search';

  @override
  String get searchForADocument => 'Search for a document...';

  @override
  String savedDocuments(Object p1) {
    return 'Saved documents ($p1)';
  }

  @override
  String get noDocuments => 'No documents';

  @override
  String get deleteTheDocument => 'Delete the document?';

  @override
  String willBePermanentlyDeletedFrom(Object p1) {
    return '\"$p1\" will be permanently deleted from your medical record.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get documentDeleted => 'Document deleted';

  @override
  String get theFileNoLongerExists => 'The file no longer exists on the device';

  @override
  String get sharingStopped => 'Sharing stopped';

  @override
  String documentSharedWith(Object p1) {
    return 'Document shared with $p1';
  }

  @override
  String get shareDocument => 'Share document';

  @override
  String get chooseTheDoctorAllowedTo =>
      'Choose the doctor allowed to view the file.';

  @override
  String get noDoctorsAreAvailableTo =>
      'No doctors are available to share with right now.';

  @override
  String get stopSharing => 'Stop sharing';

  @override
  String get uploadingTheFile => 'Uploading the file...';

  @override
  String get tapHereToUploadA => 'Tap here to upload a new test or scan';

  @override
  String get supportsPdfPngJpgFiles =>
      'Supports PDF, PNG, JPG files up to 5 MB';

  @override
  String get takeAPhotoWithThe => '📷 Take a photo with the camera';

  @override
  String get chooseAFileFromThe => '📁 Choose a file from the device';

  @override
  String get previewDocument => 'Preview document 👁️';

  @override
  String sharedWith(Object p1) {
    return 'Shared with $p1';
  }

  @override
  String get notSharedYet => 'Not shared yet';

  @override
  String get allYourMedicalFilesAre =>
      'All your medical files are encrypted and fully protected, and only authorized doctors can view them during the visit';

  @override
  String get home => 'Home';

  @override
  String get myAppointments => 'My appointments';

  @override
  String get medicalRecord => 'Medical record';

  @override
  String get account => 'Account';

  @override
  String yearsOld(Object p1, Object p2, Object p3, Object p4) {
    return '$p1 $p2 $p3 ($p4 years old)';
  }

  @override
  String get signedOut => 'Signed out';

  @override
  String get anErrorOccurredWhileLoading =>
      'An error occurred while loading data';

  @override
  String get saveOrCancelTheCurrent => 'Save or cancel the current edit first';

  @override
  String get changesSaved => 'Changes saved ✓';

  @override
  String get profile => 'Profile';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get medicalInformation => 'Medical information';

  @override
  String get settings => 'Settings';

  @override
  String get tabibakVersion100 => 'Tabibak · Version 1.0.0';

  @override
  String get editProfilePhoto => 'Edit profile photo';

  @override
  String get takeAPhotoWithThe2 => 'Take a photo with the camera';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get photoDeleted => 'Photo deleted';

  @override
  String get editing => 'Editing';

  @override
  String get edit => 'Edit';

  @override
  String get fullName => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get cannotBeEdited => '(cannot be edited)';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get governorateCity => 'Governorate / city';

  @override
  String get bloodType => 'Blood type';

  @override
  String cm(Object p1) {
    return '$p1 cm';
  }

  @override
  String get height => 'Height';

  @override
  String kg(Object p1) {
    return '$p1 kg';
  }

  @override
  String get weight => 'Weight';

  @override
  String get chronicConditions => 'Chronic conditions';

  @override
  String get noChronicConditions => 'No chronic conditions';

  @override
  String get signOut => 'Sign out?';

  @override
  String get youWillNeedToSign =>
      'You will need to sign in again to see your appointments and medical record.';

  @override
  String get signOut2 => 'Sign out';

  @override
  String get language => 'Language';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get done => 'Done';

  @override
  String get heightFrom50To250 => 'Height from 50 to 250 cm';

  @override
  String get weightFrom2To300 => 'Weight from 2 to 300 kg';

  @override
  String get thisConditionIsAlreadyAdded => 'This condition is already added';

  @override
  String get completeBloodTypeHeightAnd =>
      'Complete blood type, height, and weight';

  @override
  String get chooseBloodType => 'Choose blood type';

  @override
  String get cm2 => 'cm';

  @override
  String get kg2 => 'kg';

  @override
  String get addAChronicCondition => 'Add a chronic condition';

  @override
  String get exampleDiabetes => 'Example: diabetes';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get s256BitEncrypted => '256-bit encrypted';

  @override
  String get completeSecurePaymentViaPaymob =>
      'Complete secure payment via Paymob';

  @override
  String get cancelThePayment => 'Cancel the payment?';

  @override
  String get yourTimeWillBeHeld =>
      'Your time will be held for only 10 minutes before it is released to another patient.';

  @override
  String get continuePayment => 'Continue payment';

  @override
  String get yesCancel => 'Yes, cancel';

  @override
  String at(Object p1, Object p2) {
    return '$p1 - at $p2';
  }

  @override
  String get consultationFee2 => 'Consultation fee';

  @override
  String get electronicServiceFee => 'Electronic service fee';

  @override
  String get totalDue => 'Total due';

  @override
  String get debitCreditCards => 'Debit / credit cards';

  @override
  String get eWallets => 'E-wallets';

  @override
  String get allFinancialTransactionsAreFully =>
      'All financial transactions are fully secure through the Paymob gateway approved by the Central Bank of Egypt';

  @override
  String get thisIsADemoDesign =>
      'This is a demo design — do not enter real card details.';

  @override
  String get pleaseCheckTheEntriesIn =>
      'Please check the entries in the highlighted fields';

  @override
  String payEgpNow(Object p1) {
    return 'Pay $p1 EGP now';
  }

  @override
  String get cancelAndReturnToAppointments =>
      '✕ Cancel and return to appointments';

  @override
  String get embeddedPaymentFormPaymob => 'Embedded payment form (Paymob)';

  @override
  String get cardholderName => 'Cardholder name';

  @override
  String get cardholderNameIsRequired => 'Cardholder name is required';

  @override
  String get cardNumber => 'Card number';

  @override
  String get cardNumberIsRequired => 'Card number is required';

  @override
  String get cardNumberMustBe16 => 'Card number must be 16 digits';

  @override
  String get expiryDateMmYy => 'Expiry date (MM/YY)';

  @override
  String get invalidDate => 'Invalid date';

  @override
  String get securityCodeCvv => 'Security code CVV';

  @override
  String get invalidCode => 'Invalid code';

  @override
  String get saveCardDetailsForLater => 'Save card details for later';

  @override
  String get vodafoneCashWalletNumber010 => 'Vodafone Cash wallet number (010)';

  @override
  String get instapayAddressOrNumberIpa => 'InstaPay address or number (IPA)';

  @override
  String get orangeCashWalletNumber012 => 'Orange Cash wallet number (012)';

  @override
  String get etisalatCashWalletNumber011 => 'Etisalat Cash wallet number (011)';

  @override
  String get vodafoneCash => 'Vodafone Cash';

  @override
  String get instapay => 'InstaPay';

  @override
  String get orangeCash => 'Orange Cash';

  @override
  String get etisalatCash => 'Etisalat Cash';

  @override
  String get mobileWalletNumber => 'Mobile wallet number';

  @override
  String get pleaseEnterTheRequiredDetails =>
      'Please enter the required details';

  @override
  String get pleaseEnterAValidVodafone =>
      'Please enter a valid Vodafone number starting with 010 and 11 digits long';

  @override
  String get pleaseEnterAValidOrange =>
      'Please enter a valid Orange number starting with 012 and 11 digits long';

  @override
  String get pleaseEnterAValidEtisalat =>
      'Please enter a valid Etisalat number starting with 011 and 11 digits long';

  @override
  String get pleaseEnterAValidInstapay =>
      'Please enter a valid InstaPay address or phone number';

  @override
  String get youWillGetAMessage =>
      'You will get a message on your wallet to confirm the transaction with your PIN.';

  @override
  String get paymentSuccessful => 'Payment successful';

  @override
  String yourBookingWithOnIs(Object p1, Object p2, Object p3) {
    return 'Your booking with $p1 on $p2 - $p3 is confirmed.';
  }

  @override
  String get securePaymobPaymentGateway => 'Secure Paymob payment gateway';

  @override
  String get completingTheTransactionViaPaymob =>
      'Completing the transaction via Paymob...';

  @override
  String get reviewTheBookingDetailsBefore =>
      'Review the booking details before confirming the demo payment';

  @override
  String get doctor => 'Doctor';

  @override
  String get appointment => 'Appointment';

  @override
  String get confirmDemoPayment => 'Confirm demo payment';

  @override
  String get thisIsADemoDesign2 =>
      'This is a demo design — no real money will be charged.';

  @override
  String yourAppointmentWithWasCancelled(Object p1) {
    return 'Your appointment with $p1 was cancelled and moved to past/cancelled appointments';
  }

  @override
  String youLeftTheWaitlistOf(Object p1) {
    return 'You left the waitlist of $p1';
  }

  @override
  String get liveQueueTracking => 'Live queue tracking';

  @override
  String get thisDoctorIsNotAvailable =>
      'This doctor is not available right now';

  @override
  String get anErrorOccurredWhileLoading2 =>
      'An error occurred while loading the page';

  @override
  String get couldNotLoadDoctors => 'Could not load doctors';

  @override
  String get couldNotLoadTheProfile => 'Could not load the profile';

  @override
  String get photoUpdated => 'Photo updated';

  @override
  String get couldNotPickThePhoto => 'Could not pick the photo';

  @override
  String get youCannotCancelAnAppointment =>
      'You cannot cancel an appointment less than two hours before it';

  @override
  String get couldNotLoadTheSession => 'Could not load the session data';

  @override
  String get medicinesAddedToTheCurrent =>
      'Medicines added to the current prescription';

  @override
  String get couldNotLoadTheDashboard => 'Could not load the dashboard';

  @override
  String get theClinicIsNowOpen => 'The clinic is now open for bookings';

  @override
  String get newBookingsAreNowClosed => 'New bookings are now closed';

  @override
  String get couldNotLoadTheMedical => 'Could not load the medical record';

  @override
  String get notesSaved => 'Notes saved';

  @override
  String get couldNotSaveTheNotes => 'Could not save the notes';

  @override
  String get couldNotLoadThePrescription => 'Could not load the prescription';

  @override
  String get addAtLeastOneMedicine => 'Add at least one medicine';

  @override
  String prescriptionSavedAndSentTo(Object p1) {
    return 'Prescription saved and sent to patient $p1';
  }

  @override
  String get couldNotSaveThePrescription => 'Could not save the prescription';

  @override
  String get couldNotLoadTheData => 'Could not load the data';

  @override
  String get noChangesToSave => 'No changes to save';

  @override
  String get changesSaved2 => 'Changes saved';

  @override
  String get couldNotSaveTheChanges => 'Could not save the changes';

  @override
  String get changesCancelled => 'Changes cancelled';

  @override
  String get couldNotLoadTheSchedule => 'Could not load the schedule';

  @override
  String hoursAppliedToAllOpen(Object p1) {
    return '$p1 hours applied to all open days.';
  }

  @override
  String get thisDateIsAlreadyAdded => 'This date is already added.';

  @override
  String get dayOffAdded => 'Day off added.';

  @override
  String get defaultSettingsRestored => 'Default settings restored.';

  @override
  String get checkTheHighlightedFieldsBefore =>
      'Check the highlighted fields before saving.';

  @override
  String get workScheduleSavedAndUpdated => 'Work schedule saved and updated.';

  @override
  String get couldNotSaveTheSchedule => 'Could not save the schedule';

  @override
  String get couldNotLoadTheMedicine => 'Could not load the medicine database';

  @override
  String get noPatientIsInThe => 'No patient is in the consultation right now';

  @override
  String get thePatientWillAppearHere =>
      'The patient will appear here as soon as the assistant sends them in.';

  @override
  String get refresh => 'Refresh';

  @override
  String get lastPrescriptionIssuedToThe =>
      'Last prescription issued to the patient';

  @override
  String get currentConsultationSession => 'Current consultation session';

  @override
  String sessionTimeMinutes(Object p1) {
    return '●  Session time: $p1 minutes';
  }

  @override
  String yearsOld2(Object p1) {
    return '$p1 years old';
  }

  @override
  String get openMedicalRecordAndScans => 'Open medical record and scans';

  @override
  String get writeAnEPrescription => 'Write an e-prescription';

  @override
  String get addMedicinesDosesAndRequired =>
      'Add medicines, doses, and required tests';

  @override
  String get createANewPrescription => 'Create a new prescription';

  @override
  String get addedToThePrescription => 'Added to the prescription';

  @override
  String get repeatThePreviousPrescription =>
      'Repeat the previous prescription';

  @override
  String get referForFollowUpRequest => 'Refer for follow-up / request tests';

  @override
  String get goToTestRequestsFollow => 'Go to test requests / follow-up';

  @override
  String get endSessionAndCallThe => 'End session and call the next patient';

  @override
  String endTheSessionOf(Object p1) {
    return 'End the session of $p1?';
  }

  @override
  String get theNotesWillBeSaved =>
      'The notes will be saved and the next patient in the queue will be called.';

  @override
  String get confirmEnding => 'Confirm ending';

  @override
  String callingTheNextPatientNumber(Object p1, Object p2) {
    return ' Calling the next patient: $p1 (number $p2)';
  }

  @override
  String get sessionEnded => 'Session ended';

  @override
  String sessionTimeMinutes2(Object p1, Object p2) {
    return 'Session time $p1 minutes.$p2';
  }

  @override
  String get startTheNextPatientS => 'Start the next patient\'s session';

  @override
  String get showTheSessionAgain => 'Show the session again';

  @override
  String get todayAtAGlance => 'Today at a glance';

  @override
  String get todaySCases => 'Today\'s cases';

  @override
  String get cases => 'cases';

  @override
  String seenWaiting(Object p1, Object p2) {
    return '$p1 seen • $p2 waiting';
  }

  @override
  String get todaySCollection => 'Today\'s collection';

  @override
  String get egp2 => 'EGP';

  @override
  String get cashAndOnline => 'Cash and online';

  @override
  String get thisWeekSCollection => 'This week\'s collection';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get startANewConsultation => 'Start a new consultation';

  @override
  String get startWithTheNextCase => 'Start with the next case in the queue';

  @override
  String get inviteAnAssistant => 'Invite an assistant';

  @override
  String get sendAnInvitationToTheir => 'Send an invitation to their email';

  @override
  String get medicineGuide => 'Medicine guide';

  @override
  String get searchByNameOrIngredient => 'Search by name or ingredient';

  @override
  String get todaySAppointments => 'Today\'s appointments';

  @override
  String get clinicOpen => 'Clinic open 🟢';

  @override
  String get clinicClosed => 'Clinic closed 🔴';

  @override
  String get acceptingPatientsAndBookingsNow =>
      'Accepting patients and bookings now';

  @override
  String get newBookingsAreTemporarilyPaused =>
      'New bookings are temporarily paused';

  @override
  String clinicClosed2(Object p1) {
    return '$p1: clinic closed';
  }

  @override
  String fromTo(Object p1, Object p2, Object p3) {
    return '$p1: from $p2 to $p3';
  }

  @override
  String get workingHours2 => 'Working hours';

  @override
  String get sent => 'Sent';

  @override
  String get enterTheAssistantSEmail =>
      'Enter the assistant\'s email. When they register with the same email as an assistant, they will be linked to you automatically.';

  @override
  String get sending => 'Sending...';

  @override
  String get sendInvitation => 'Send invitation';

  @override
  String get pendingInvitations => 'Pending invitations';

  @override
  String get cancelInvitation => 'Cancel invitation';

  @override
  String get linkedAssistants => 'Linked assistants';

  @override
  String get unlink => 'Unlink';

  @override
  String get schedule => 'Schedule';

  @override
  String get myAccount => 'My account';

  @override
  String get createAnEPrescription => 'Create an e-prescription';

  @override
  String get previewPrescription => 'Preview prescription';

  @override
  String get diagnosis => 'Diagnosis: ';

  @override
  String selectedMedicines(Object p1) {
    return 'Selected medicines ($p1)';
  }

  @override
  String get medicineCatalog => 'Medicine catalog';

  @override
  String get noMedicinesInThePrescription => 'No medicines in the prescription';

  @override
  String get addAMedicineOrSearch =>
      'Add a medicine or search the medicine catalog.';

  @override
  String get addAnotherMedicine => 'Add another medicine';

  @override
  String get medicineName => 'Medicine name';

  @override
  String get deleteMedicine => 'Delete medicine';

  @override
  String get timesPerDay => 'Times per day';

  @override
  String get treatmentDuration => 'Treatment duration';

  @override
  String get instructionsWithFood => 'Instructions with food';

  @override
  String get notes => 'Notes';

  @override
  String get requiredTestsAndScansOptional =>
      'Required tests and scans (optional)';

  @override
  String selected2(Object p1) {
    return '$p1 selected';
  }

  @override
  String get enterAnotherTestOrScan => 'Enter another test or scan name';

  @override
  String get doctorSInstructions => 'Doctor\'s instructions';

  @override
  String get writeAdviceAndInstructionsFor =>
      'Write advice and instructions for the patient...';

  @override
  String get digitalSignature => 'Digital signature';

  @override
  String get theStampAndSignatureAppear =>
      'The stamp and signature appear on the prescription automatically when saved and sent.';

  @override
  String get previewPrescriptionLayout => 'Preview prescription layout';

  @override
  String prescriptionSavedForPatient(Object p1) {
    return 'Prescription saved for patient $p1';
  }

  @override
  String get saveAndSendThePrescription =>
      'Save and send the prescription to the patient';

  @override
  String get age2 => 'Age';

  @override
  String get date => 'Date';

  @override
  String get diagnosis2 => 'Diagnosis';

  @override
  String get noMedicinesAddedYet => 'No medicines added yet.';

  @override
  String note(Object p1) {
    return 'Note: $p1';
  }

  @override
  String get requiredTestsAndScans => 'Required tests and scans';

  @override
  String get saved => 'Saved';

  @override
  String get previewOnlyNotSavedYet => 'Preview only, not saved yet';

  @override
  String get okBackToEditing => 'OK, back to editing';

  @override
  String get pleaseCorrectTheHighlightedFields =>
      'Please correct the highlighted fields';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get basicInformation => 'Basic information';

  @override
  String get fullName2 => 'Full name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get nationalId => 'National ID';

  @override
  String get qualificationsAndDegree => 'Qualifications and degree';

  @override
  String get mainSpecialty => 'Main specialty';

  @override
  String get practiceLicenseNumber => 'Practice license number';

  @override
  String get writeAboutYourExperienceCareer =>
      'Write about your experience, career, and main achievements...';

  @override
  String get pricingAndAddress => 'Pricing and address';

  @override
  String get consultationFollowUpPrice => 'Consultation / follow-up price';

  @override
  String get enterTheFollowUpPrice => 'Enter the follow-up price';

  @override
  String get editPersonalAndProfessionalInformation =>
      'Edit personal and professional information';

  @override
  String get saving => 'Saving...';

  @override
  String get save2 => 'Save 💾';

  @override
  String get changeProfilePhoto => 'Change profile photo';

  @override
  String get aFormalPhotoInMedical =>
      'A formal photo in medical attire is preferred, 5 MB max';

  @override
  String get subSpecialties => 'Sub-specialties';

  @override
  String get cancelChanges => 'Cancel changes';

  @override
  String get saveChangesAndRepublish => 'Save changes and republish';

  @override
  String get addASubSpecialty => 'Add a sub-specialty';

  @override
  String get specialtyName => 'Specialty name';

  @override
  String get enterTheSpecialtyName => 'Enter the specialty name';

  @override
  String get chooseTheDayOffDate => 'Choose the day off date';

  @override
  String get select => 'Select';

  @override
  String get appointmentAndWorkScheduleSettings =>
      'Appointment and work schedule settings';

  @override
  String get notSaved => 'Not saved';

  @override
  String get enterANumberFrom1 => 'Enter a number from 1 to 60.';

  @override
  String theMaximumIsLargerThan(Object p1) {
    return 'The maximum is larger than the capacity of the longest day ($p1 appointments).';
  }

  @override
  String get bookingStopsAutomaticallyWhenThis =>
      'Booking stops automatically when this number is reached.';

  @override
  String get generalSessionSettings => 'General session settings';

  @override
  String get visitDuration => 'Visit duration';

  @override
  String get maximumVisitsPatientsDay => 'Maximum visits (patients/day)';

  @override
  String minutes(Object p1) {
    return '$p1 minutes';
  }

  @override
  String get setClinicDaysAndHours => 'Set clinic days and hours';

  @override
  String daysHoursPerWeek(Object p1, Object p2) {
    return '$p1 days · $p2 hours per week';
  }

  @override
  String get openForBooking => 'Open for booking';

  @override
  String get weeklyDayOffClosed => 'Weekly day off (closed)';

  @override
  String get dayOffClosed => 'Day off (closed)';

  @override
  String get startOfWork => 'Start of work';

  @override
  String get endOfWork => 'End of work';

  @override
  String get theEndTimeMustBe => 'The end time must be after the start time.';

  @override
  String fitsVisitAppointments(Object p1) {
    return 'Fits $p1 visit appointments';
  }

  @override
  String get applyToAllOpenDays => 'Apply to all open days';

  @override
  String get upcomingDaysOffAndExceptions => 'Upcoming days off and exceptions';

  @override
  String get noUpcomingDaysOff => 'No upcoming days off.';

  @override
  String get addANewDayOff => 'Add a new day off';

  @override
  String get reasonForTheDayOff => 'Reason for the day off (optional)';

  @override
  String get examplePersonalLeave => 'Example: personal leave';

  @override
  String get dayOffDate => 'Day off date';

  @override
  String get addDayOff => 'Add day off';

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String get saving2 => 'Saving…';

  @override
  String checkFieldsBeforeSaving(Object p1) {
    return 'Check $p1 fields before saving';
  }

  @override
  String get saveAndUpdateTheWork => 'Save and update the work schedule';

  @override
  String get informationAndPricesAreFor =>
      'Information and prices are for guidance only and may change. Check with the Egyptian Drug Authority or a pharmacist before dispensing.';

  @override
  String get startBySearchingForA => 'Start by searching for a medicine';

  @override
  String get typeTheMedicineNameIn =>
      'Type the medicine name in Arabic or English, or the active ingredient, or choose a category.';

  @override
  String get noMedicinesMatchTheSearch => 'No medicines match the search';

  @override
  String get tryChangingTheSearchTerm =>
      'Try changing the search term or choosing another category.';

  @override
  String get showMore => 'Show more';

  @override
  String get egyptianMedicineAndAlternativesGuide =>
      'Egyptian medicine and alternatives guide';

  @override
  String medicinesAddedToThePrescription(Object p1) {
    return '📋 Medicines added to the prescription: $p1';
  }

  @override
  String get searchByMedicineNameOr =>
      'Search by medicine name or active ingredient...';

  @override
  String medicinesSelected(Object p1) {
    return '$p1 medicines selected';
  }

  @override
  String get confirmPrescription => 'Confirm prescription';

  @override
  String medicinesAddedToThePrescription2(Object p1) {
    return '$p1 medicines added to the prescription';
  }

  @override
  String get previewOfTheListThat =>
      'Preview of the list that will be sent to the e-prescription screen';

  @override
  String get addToPrescriptionAndGo => 'Add to prescription and go back';

  @override
  String get backToTheGuide => 'Back to the guide';

  @override
  String get activeIngredient => 'Active ingredient: ';

  @override
  String manufacturer(Object p1) {
    return 'Manufacturer: $p1';
  }

  @override
  String get priceNotAvailable => 'Price not available';

  @override
  String get noAlternativesWithTheSame =>
      'No alternatives with the same active ingredient';

  @override
  String showAlternativesWithTheSame(Object p1) {
    return 'Show alternatives with the same active ingredient ($p1)';
  }

  @override
  String get removeFromThePrescription => 'Remove from the prescription';

  @override
  String get addToTheCurrentPrescription => 'Add to the current prescription';

  @override
  String get egyptianAlternativesAndEquivalents =>
      'Egyptian alternatives and equivalents';

  @override
  String get originalMedicine => 'Original medicine';

  @override
  String saveEgp(Object p1) {
    return 'Save $p1 EGP';
  }

  @override
  String get selected3 => 'Selected';

  @override
  String get selectAsAlternative => 'Select as alternative';

  @override
  String alternativesShareTheSameActive(Object p1) {
    return 'Alternatives share the same active ingredient only; check the concentration and form. $p1';
  }

  @override
  String get patient => 'Patient';

  @override
  String get dayOff => 'Day off';

  @override
  String get pm => 'PM';

  @override
  String get am => 'AM';

  @override
  String get couldNotLoadTodayS => 'Could not load today\'s data';

  @override
  String get couldNotLoadTheQueue => 'Could not load the queue';

  @override
  String get theClinicIsClosed => 'The clinic is closed';

  @override
  String get noPatientsWaiting => 'No patients waiting';

  @override
  String patientEnteredTheClinic(Object p1) {
    return 'Patient #$p1 entered the clinic';
  }

  @override
  String get couldNotLoadTheData2 => 'Could not load the data';

  @override
  String get dataSaved => 'Data saved';

  @override
  String get couldNotSaveTheData => 'Could not save the data, please try again';

  @override
  String get photoChanged => 'Photo changed';

  @override
  String get dataVerifiedThePasswordChange =>
      'Data verified. The password change will take effect once it is connected to the server';

  @override
  String get theLiveQueueOnlyWorks =>
      'The live queue only works on the visit day. This is a preview of an upcoming day';

  @override
  String get finishTheCurrentVisitFirst => 'Finish the current visit first';

  @override
  String get noPatientInside => 'No patient inside';

  @override
  String get visitDoneAndPatientLeft =>
      'Visit done and patient left. Ready for the next patient';

  @override
  String wasReturnedToTheQueue(Object p1) {
    return '$p1 was returned to the queue';
  }

  @override
  String get noNextPatient => 'No next patient';

  @override
  String get noOtherPatientIsWaiting =>
      'No other patient is waiting, so this cannot be moved back';

  @override
  String wasMovedToTheFront(Object p1) {
    return '$p1 was moved to the front of the waiting list';
  }

  @override
  String get markedAsAbsent => 'Marked as absent';

  @override
  String get enterAValidEmail => 'Enter a valid email';

  @override
  String get invitationSentTheAssistantShould =>
      'Invitation sent. The assistant should sign up with the same email.';

  @override
  String get youAreNotAllowedTo =>
      'You are not allowed to send this invitation (the email may be invited by another doctor)';

  @override
  String get couldNotSendTheInvitation =>
      'Could not send the invitation, try again';

  @override
  String get invitationCancelled => 'Invitation cancelled';

  @override
  String get couldNotCancelTheInvitation => 'Could not cancel the invitation';

  @override
  String get assistantUnlinked => 'Assistant unlinked';

  @override
  String get couldNotUnlink => 'Could not unlink';

  @override
  String get couldNotLoadTheBooking => 'Could not load the booking requests';

  @override
  String get couldNotConfirmYourAppointment =>
      'Could not confirm your appointment';

  @override
  String get theClinicIsClosedOpen => 'The clinic is closed, open it first';

  @override
  String dailyCapacityIsFullPatients(Object p1) {
    return 'Daily capacity is full ($p1 patients)';
  }

  @override
  String patientIsAlreadyInThe(Object p1) {
    return 'Patient $p1 is already in the queue';
  }

  @override
  String get couldNotLoadTheRequests => 'Could not load the requests';

  @override
  String get couldNotAddThePatient =>
      'Could not add the patient to the queue, try again';

  @override
  String sAppointmentConfirmedAndA(Object p1) {
    return '$p1\'s appointment confirmed and a notification sent';
  }

  @override
  String get noRequests => 'No requests';

  @override
  String get couldNotAcceptTheRequests =>
      'Could not accept the requests, try again';

  @override
  String requestsAcceptedAndTheirAppointments(Object p1) {
    return '$p1 requests accepted and their appointments confirmed';
  }

  @override
  String requestsAcceptedAndFailedCapacity(Object p1, Object p2) {
    return '$p1 requests accepted, and $p2 failed (capacity, duplicate or sending error)';
  }

  @override
  String apologySentTo(Object p1) {
    return 'Apology sent to $p1';
  }

  @override
  String filledInTheDataOf(Object p1) {
    return 'Filled in the data of $p1';
  }

  @override
  String get thisPatientIsAlreadyIn => 'This patient is already in the queue';

  @override
  String get couldNotLoadTodayS2 => 'Could not load today\'s queue, try again';

  @override
  String get paidOnline => 'Paid online 🟢';

  @override
  String get cashAtTheClinic => 'Cash at the clinic 🟡';

  @override
  String welcome3(Object p1) {
    return 'Welcome, $p1 👋';
  }

  @override
  String get clinicIsOpen => 'Clinic is open 🟢';

  @override
  String get theQueueIsOpenFor => 'The queue is open for patients';

  @override
  String get theQueueIsPaused => 'The queue is paused';

  @override
  String get todaySAttendance => 'Today\'s attendance';

  @override
  String patients3(Object p1, Object p2) {
    return '$p1 / $p2 patients';
  }

  @override
  String enteredWaiting(Object p1, Object p2) {
    return '$p1 entered | $p2 waiting';
  }

  @override
  String get cashCollected => 'Cash collected';

  @override
  String get finalAmountAtTheClinic => 'Final amount at the clinic';

  @override
  String get smartWaitlist => 'Smart waitlist';

  @override
  String patients4(Object p1) {
    return '$p1 patients';
  }

  @override
  String get waitingForOpenings => 'Waiting for openings';

  @override
  String get newManualBooking => 'New manual booking';

  @override
  String get manageTheQueue => 'Manage the queue';

  @override
  String get currentPatientInside => 'Current patient inside';

  @override
  String ticketInsideNow(Object p1) {
    return 'Ticket #$p1 - inside now 🩺';
  }

  @override
  String callTheNextPatient(Object p1) {
    return '⏭️ Call the next patient (#$p1)';
  }

  @override
  String get showLess => 'Show less';

  @override
  String get showAll => 'Show all ➔';

  @override
  String get noPatientsWaiting2 => 'No patients waiting';

  @override
  String get checkInANewWalk => '➕ Check in a new walk-in patient';

  @override
  String get clinicVisitPaidOnline => 'Clinic visit (paid online)';

  @override
  String get clinicVisitPayAtThe => 'Clinic visit (pay at the clinic)';

  @override
  String get youWillBeLoggedOut =>
      'You will be logged out of your account on this device.';

  @override
  String get couldNotLogOutPlease => 'Could not log out, please try again';

  @override
  String get assistant => 'Assistant';

  @override
  String get city => 'City';

  @override
  String get linkedDoctor => 'Linked doctor';

  @override
  String get notLinkedToADoctor => 'Not linked to a doctor';

  @override
  String get languageSaved => 'Language saved';

  @override
  String at2(Object p1) {
    return '📅 At $p1';
  }

  @override
  String at3(Object p1, Object p2) {
    return '📅 $p1 - at $p2';
  }

  @override
  String rejectSRequest(Object p1) {
    return 'Reject $p1\'s request';
  }

  @override
  String get writeTheReasonForRejection =>
      'Write the reason for rejection (or pick a ready one) so the apology reaches the patient.';

  @override
  String get confirmCashBookings => 'Confirm cash bookings';

  @override
  String pendingRequests(Object p1) {
    return 'Pending: $p1 requests';
  }

  @override
  String get cashBookingsWaitingForYour =>
      'Cash bookings waiting for your confirmation. Online bookings are confirmed automatically after payment.';

  @override
  String get noPendingBookingRequestsRight =>
      'No pending booking requests right now!\\nAll bookings are confirmed ✅';

  @override
  String get reloadTheDemoRequests => 'Reload the demo requests';

  @override
  String acceptAllInOneTap(Object p1) {
    return '✅ Accept all in one tap ($p1)';
  }

  @override
  String get noRequestsInThisCategory => 'No requests in this category.';

  @override
  String get bookedFromTheApp => 'Booked from the app 📱';

  @override
  String get viaTheWaitlist => 'Via the waitlist 🔔';

  @override
  String egp3(Object p1, Object p2) {
    return '🩺 $p1 ($p2 EGP)';
  }

  @override
  String get waitingForPaymentAtThe => 'Waiting for payment at the clinic 🟡';

  @override
  String get acceptAndConfirmTheAppointment =>
      '✅ Accept and confirm the appointment';

  @override
  String get rejectTheRequest => '❌ Reject the request';

  @override
  String get notificationMessageToThePatient =>
      'Notification message to the patient';

  @override
  String get writeACustomMessageTo => 'Write a custom message to the patient…';

  @override
  String get sendApology => 'Send apology 📨';

  @override
  String get liveQueueManagement => 'Live queue management';

  @override
  String get liveUpdate2 => 'Live update 🟢';

  @override
  String remainingPatients(Object p1) {
    return 'Remaining: $p1 patients';
  }

  @override
  String get previewOfAnUpcomingDay =>
      'Preview of an upcoming day. Queue actions are available only on the visit day';

  @override
  String get tapEnteredTheClinicNow =>
      'Tap \"Entered the clinic now\" to bring in the next patient';

  @override
  String currentPatientInsideTicket(Object p1) {
    return '🩺 Current patient inside - Ticket #$p1';
  }

  @override
  String get timeSpent => '⏱️ Time spent:';

  @override
  String get visitDoneAndLeft => '✅ Visit done and left';

  @override
  String get waitOutsideBackToThe => '⏸️ Wait outside / back to the queue';

  @override
  String get noOtherPatientsInThe => 'No other patients in the queue.';

  @override
  String nextPatient(Object p1) {
    return 'Next patient #$p1';
  }

  @override
  String appointment2(Object p1) {
    return 'Appointment: $p1';
  }

  @override
  String get enteredTheClinicNow => '🚪 Entered the clinic now';

  @override
  String get backToWaiting => '↩️ Back to waiting';

  @override
  String get absentDidNotShowUp => '❌ Absent / did not show up';

  @override
  String waiting(Object p1) {
    return '⏳ Waiting ($p1)';
  }

  @override
  String done2(Object p1) {
    return '✅ Done ($p1)';
  }

  @override
  String absentCancelled(Object p1) {
    return '🚫 Absent/cancelled ($p1)';
  }

  @override
  String get payAtTheClinic2 => 'Pay at the clinic 🟡';

  @override
  String get appointmentPostponedBy10Minutes =>
      'Appointment postponed by 10 minutes';

  @override
  String get appointmentMovedEarlier => 'Appointment moved earlier';

  @override
  String get postponeTheAppointmentBy10 =>
      'Postpone the appointment by 10 minutes';

  @override
  String get moveTheAppointmentEarlier => 'Move the appointment earlier';

  @override
  String get markAsAbsent => 'Mark as absent';

  @override
  String get noPatientsHaveBeenSeen => 'No patients have been seen yet';

  @override
  String get noAbsentPatients => 'No absent patients';

  @override
  String get manualWalkInBooking => 'Manual walk-in booking';

  @override
  String get searchByPatientName => 'Search by patient name';

  @override
  String get noPatientRegisteredWithThis =>
      'No patient registered with this data';

  @override
  String get recallAPatientSLast => '🔍 Recall a patient\'s last data';

  @override
  String get basicPatientData => 'Basic patient data';

  @override
  String get name => 'Name';

  @override
  String get patientSFullName => 'Patient\'s full name';

  @override
  String get ageInYears => 'Age in years';

  @override
  String get male => '👨 Male';

  @override
  String get female => '👩 Female';

  @override
  String get visitType2 => 'Visit type';

  @override
  String get newVisit => '🆕 New visit';

  @override
  String get followUpConsultation => '🔄 Follow-up / consultation';

  @override
  String get showTestsScans => '🧪 Show tests / scans';

  @override
  String get visitPriceEgp => 'Visit price (EGP)';

  @override
  String get enterTheVisitPrice => 'Enter the visit price';

  @override
  String get patientSPositionInToday => 'Patient\'s position in today\'s queue';

  @override
  String get expectedTicketNumber => 'Expected ticket number';

  @override
  String get expectedEntryTime => '⏱️ Expected entry time';

  @override
  String get emergencyEntryPriority => 'Emergency / entry priority ⚠️';

  @override
  String get thePatientMovesUpIn =>
      'The patient moves up in the queue and the ticket number updates';

  @override
  String get cancelAndReset => '✖ Cancel and reset';

  @override
  String get resetDone => 'Reset done';

  @override
  String confirmBookingAndIssueTicket(Object p1) {
    return '✅ Confirm booking and issue ticket (#$p1)';
  }

  @override
  String get bookedAndTicketIssued => 'Booked and ticket issued';

  @override
  String get ticketNumber => 'Ticket number';

  @override
  String expectedEntry(Object p1, Object p2) {
    return 'Expected entry ~$p1$p2';
  }

  @override
  String get bookAnotherPatient => '➕ Book another patient';

  @override
  String get now => 'Now';

  @override
  String minutesAgo(Object p1) {
    return '$p1 minutes ago';
  }

  @override
  String hoursAgo(Object p1) {
    return '$p1 hours ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(Object p1) {
    return '$p1 days ago';
  }

  @override
  String get fileSizeIsLargerThan => 'File size is larger than 5 MB';

  @override
  String get imageSizeIsLargerThan => 'Image size is larger than 5 MB';

  @override
  String get couldNotPickTheImage => 'Could not pick the image';

  @override
  String get couldNotPickTheFile => 'Could not pick the file';

  @override
  String get couldNotLoadTheNotifications => 'Could not load the notifications';

  @override
  String get allNotificationsMarkedAsRead => 'All notifications marked as read';

  @override
  String get actionDone => 'Action done';

  @override
  String get offerDeclined => 'Offer declined';

  @override
  String get offerDeclinedAndPassedTo =>
      'Offer declined and passed to the next person';

  @override
  String get thisAccountIsNotAuthorized =>
      'This account is not authorized to access the admin panel.';

  @override
  String get couldNotSignInPlease => 'Could not sign in. Please try again.';

  @override
  String get checkYourInternetConnectionAnd =>
      'Check your internet connection and try again.';

  @override
  String get tooManyAttemptsWaitA =>
      'Too many attempts. Wait a bit and try again.';

  @override
  String get enterAValidEmailAddress => 'Enter a valid email address.';

  @override
  String get theEmailOrPasswordIs => 'The email or password is incorrect.';

  @override
  String get couldNotVerifyAdminPermission =>
      'Could not verify admin permission. Please try again.';

  @override
  String get signOutDidNotComplete =>
      'Sign-out did not complete and the account is still signed in on this browser. Tap \"Retry sign-out\".';

  @override
  String get couldNotLoadTheRequests2 =>
      'Could not load the requests. Please try again.';

  @override
  String get theDoctorWasApproved => 'The doctor was approved.';

  @override
  String get approvalFailedPleaseTryAgain =>
      'Approval failed. Please try again.';

  @override
  String get theRejectionReasonMustBe =>
      'The rejection reason must be under 300 characters.';

  @override
  String get theRequestWasRejectedAnd =>
      'The request was rejected and the reason saved.';

  @override
  String get rejectionFailedPleaseTryAgain =>
      'Rejection failed. Please try again.';

  @override
  String get theSuspensionReasonMustBe =>
      'The suspension reason must be under 300 characters.';

  @override
  String get theDoctorAccountWasSuspended =>
      'The doctor account was suspended.';

  @override
  String get suspensionFailedPleaseTryAgain =>
      'Suspension failed. Please try again.';

  @override
  String get theDoctorWasReactivated => 'The doctor was reactivated.';

  @override
  String get adminSignIn => 'Admin sign in';

  @override
  String get enterTheEmailAndPassword => 'Enter the email and password';

  @override
  String get signIn => 'Sign in';

  @override
  String get retrySignOut => 'Retry sign-out';

  @override
  String get registrationNumber => 'Registration number';

  @override
  String get syndicateCard2 => 'Syndicate card';

  @override
  String get suspensionReason => 'Suspension reason';

  @override
  String get rejectionReason => 'Rejection reason';

  @override
  String get suspensionReasonRequired => 'Suspension reason (required)';

  @override
  String get rejectionReasonRequired => 'Rejection reason (required)';

  @override
  String get writeTheReasonForSuspending =>
      'Write the reason for suspending the account. The doctor will see it';

  @override
  String get writeWhatTheDoctorNeeds =>
      'Write what the doctor needs to correct';

  @override
  String get pleaseWriteTheReasonFirst => 'Please write the reason first.';

  @override
  String get confirmSuspension => 'Confirm suspension';

  @override
  String get confirmRejection => 'Confirm rejection';

  @override
  String get suspendAccount => 'Suspend account';

  @override
  String get reactivate => 'Reactivate';

  @override
  String get reject => 'Reject';

  @override
  String get approveAfterReview => 'Approve after review';

  @override
  String get approve => 'Approve';

  @override
  String get notProvided => 'Not provided';

  @override
  String get noCardImageToShow => 'No card image to show';

  @override
  String get couldNotShowTheCard => 'Could not show the card image';

  @override
  String get loadingTheImage => 'Loading the image...';

  @override
  String get tapToZoom => 'Tap to zoom';

  @override
  String get couldNotShowTheImage => 'Could not show the image';

  @override
  String get underReview => 'Under review';

  @override
  String get approved => 'Approved';

  @override
  String get suspended => 'Suspended';

  @override
  String get rejected => 'Rejected';

  @override
  String get doctorRequests => 'Doctor requests';

  @override
  String get couldNotLoadTheRequests3 => 'Could not load the requests.';

  @override
  String get searchByNameEmailOr => 'Search by name, email or specialty';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterBySpecialty => 'Filter by specialty';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String results(Object p1) {
    return '$p1 results';
  }

  @override
  String get noRequestsUnderReview => 'No requests under review.';

  @override
  String get noApprovedDoctorsYet => 'No approved doctors yet.';

  @override
  String get noSuspendedDoctors => 'No suspended doctors.';

  @override
  String get noRejectedRequests => 'No rejected requests.';

  @override
  String get noResultsMatchTheSearch => 'No results match the search.';

  @override
  String get specialtyNotProvided => 'Specialty not provided';

  @override
  String get approved2 => 'Approved';

  @override
  String get rejected2 => 'Rejected';

  @override
  String get suspended2 => 'Suspended';

  @override
  String get all => 'All';

  @override
  String get appointments => 'Appointments';

  @override
  String get paymobPayments => 'Paymob payments';

  @override
  String get arrivals => 'Arrivals';

  @override
  String get clinicAndAssistantNotifications =>
      'Clinic and assistant notifications';

  @override
  String youHaveNewNotifications(Object p1) {
    return 'You have $p1 new notifications';
  }

  @override
  String get noNewNotifications => 'No new notifications';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noNotificationsHere => 'No notifications here';

  @override
  String get weWillTellYouAs =>
      'We will tell you as soon as anything new arrives.';

  @override
  String get doctorNotifications => 'Doctor notifications';

  @override
  String get noNotificationsRightNow => 'No notifications right now';

  @override
  String get alertsAndNotifications => 'Alerts and notifications';

  @override
  String unreadNotifications(Object p1) {
    return '$p1 unread notifications';
  }

  @override
  String get waitlist => 'Waitlist';

  @override
  String get ePrescription => 'E-prescription';

  @override
  String get thePrescriptionIsNotAvailable =>
      'The prescription is not available on your device yet. Check your internet connection and tap Retry.';

  @override
  String get noMedicinesWereAdded => 'No medicines were added.';

  @override
  String get ePrescription2 => 'E-prescription';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String reviews(Object p1, Object p2) {
    return '⭐ $p1 ($p2 reviews)';
  }

  @override
  String waitMinutes(Object p1) {
    return '🕒 Wait $p1 minutes';
  }

  @override
  String get done3 => 'Done ✅';

  @override
  String get insideNow => 'Inside now 🩺';

  @override
  String get nextPatient2 => 'Next patient ⏳';

  @override
  String get absent => 'Absent';

  @override
  String get waiting2 => 'Waiting';

  @override
  String get you => 'You';

  @override
  String get sentOn => 'Sent';

  @override
  String get prioritySuffix => ' · Priority ⚠️';
}
