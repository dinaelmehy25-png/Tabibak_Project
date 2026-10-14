class ApiEndpoints {
  ApiEndpoints._();

  /// Override per environment:
  /// flutter run --dart-define=API_BASE_URL=https://api.example.com/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.tabibak.example/v1',
  );
  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'wss://api.tabibak.example/ws',
  );

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyDoctorCode = '/auth/assistant/verify-code';

  // Patient
  static const String doctors = '/doctors';
  static String doctorById(String id) => '/doctors/$id';
  static const String appointments = '/patient/appointments';
  static const String waitlist = '/patient/waitlist';
  static const String paymobIframe = '/payments/paymob/iframe';
  static const String medicalRecords = '/patient/records';

  // Doctor
  static const String doctorDashboard = '/doctor/dashboard';
  static const String assistants = '/doctor/assistants';
  static const String prescriptions = '/doctor/prescriptions';
  static const String drugs = '/drugs';
  static const String schedule = '/doctor/schedule';
  static const String doctorProfile = '/doctor/profile';

  // Assistant
  static const String queue = '/assistant/queue';
  static const String cashBookings = '/assistant/cash-bookings';
  static const String bookingRequests = '/assistant/booking-requests';
  static const String cashSummary = '/assistant/cash-summary';

  // Notifications
  static const String notifications = '/notifications';
}
