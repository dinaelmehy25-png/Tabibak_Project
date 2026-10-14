/// All route paths. Role prefixes (/patient, /doctor, /assistant) are guarded.
class AppRoutes {
  AppRoutes._();

  // Public (auth)
  static const splash = '/';
  static const accountType = '/account-type';
  static const patientLogin = '/login/patient';
  static const staffLogin = '/login/staff';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyDoctorCode = '/verify-doctor-code';

  // Patient
  static const patientHome = '/patient/home';
  static const doctorsDirectory = '/patient/doctors';
  static const doctorProfile = '/patient/doctors/:id';
  static const bookAppointment = '/patient/book/:doctorId';
  static const myAppointments = '/patient/appointments';
  static const liveQueueTracker = '/patient/queue/:appointmentId';
  static const paymobWebview = '/patient/payment';
  static const bookingResult = '/patient/booking-result';
  static const patientRecords = '/patient/records';
  static const patientProfile = '/patient/profile';
  static const patientNotifications = '/patient/notifications';

  // Doctor
  static const doctorDashboard = '/doctor/dashboard';
  static const manageAssistants = '/doctor/assistants';
  static const consultation = '/doctor/consultation/:ticketId';
  static const ePrescription = '/doctor/prescription';
  static const voiceRecording = '/doctor/prescription/voice';
  static const pharmacyCatalog = '/doctor/pharmacy';
  static const doctorViewRecords = '/doctor/records/:patientId';
  static const manageSchedule = '/doctor/schedule';
  static const editDoctorProfile = '/doctor/profile/edit';
  static const doctorNotifications = '/doctor/notifications';

  // Assistant
  static const assistantHome = '/assistant/home';
  static const liveQueueControl = '/assistant/queue';
  static const manualCashBooking = '/assistant/cash-booking';
  static const bookingApprovals = '/assistant/booking-requests';
  static const cashSummary = '/assistant/cash-summary';
  static const assistantNotifications = '/assistant/notifications';

  static const publicRoutes = <String>{
    splash,
    accountType,
    patientLogin,
    staffLogin,
    register,
    forgotPassword,
    verifyDoctorCode,
  };

  /// path → readable name (used by the placeholder builder until real views exist).
  static const table = <String, String>{
    splash: 'SplashScreen',
    accountType: 'AccountTypeScreen',
    patientLogin: 'PatientLoginScreen',
    staffLogin: 'MedicalStaffLoginScreen',
    register: 'RegisterScreen',
    forgotPassword: 'ForgotPasswordScreen',
    verifyDoctorCode: 'VerifyDoctorCodeScreen',
    patientHome: 'PatientHomeScreen',
    doctorsDirectory: 'DoctorsDirectoryScreen',
    doctorProfile: 'DoctorProfileScreen',
    bookAppointment: 'BookAppointmentScreen',
    myAppointments: 'MyAppointmentsWaitlistScreen',
    liveQueueTracker: 'LiveQueueTrackerScreen',
    paymobWebview: 'PaymobWebviewScreen',
    bookingResult: 'BookingResultScreen',
    patientRecords: 'PatientMedicalRecordsScreen',
    patientProfile: 'PatientProfileScreen',
    patientNotifications: 'PatientNotificationsScreen',
    doctorDashboard: 'DoctorDashboardScreen',
    manageAssistants: 'ManageAssistantsScreen',
    consultation: 'ConsultationScreen',
    ePrescription: 'EPrescriptionScreen',
    voiceRecording: 'VoiceRecordingScreen',
    pharmacyCatalog: 'PharmacyCatalogScreen',
    doctorViewRecords: 'DoctorViewRecordsScreen',
    manageSchedule: 'ManageScheduleScreen',
    editDoctorProfile: 'EditDoctorProfileScreen',
    doctorNotifications: 'DoctorNotificationsScreen',
    assistantHome: 'AssistantHomeScreen',
    liveQueueControl: 'LiveQueueControlScreen',
    manualCashBooking: 'ManualCashBookingScreen',
    bookingApprovals: 'BookingApprovalRequestsScreen',
    cashSummary: 'CashCollectionSummaryScreen',
    assistantNotifications: 'AssistantNotificationsScreen',
  };
}
