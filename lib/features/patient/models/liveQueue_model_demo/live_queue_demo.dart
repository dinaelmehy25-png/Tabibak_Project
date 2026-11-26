import '../appointmemt_model_demo/appointment_demo.dart';

class LiveQueueDemo {
  LiveQueueDemo._();

  static const String defaultDoctorName = AppointmentDemo.sampleDoctorName;
  static const String defaultSpecialty = AppointmentDemo.liveQueueSpecialty;
  static const String defaultLocation = AppointmentDemo.liveQueueLocation;
  static const String defaultDoctorIcon = '👨‍⚕️';

  static const int defaultMyTicketNumber =
      AppointmentDemo.defaultMyTicketNumber;
  static const int defaultCurrentServingNumber =
      AppointmentDemo.defaultCurrentServingNumber;
  static const int defaultTotalTickets = AppointmentDemo.defaultTotalTickets;

  static const int minutesPerPatient = 15;
  static const int delayMinutes = 10;

  static const String nowTimeLabel = '(05:00 مساءً)';
  static const String normalEstimatedTimeLabel = '(05:15 مساءً)';
  static const String delayedEstimatedTimeLabel = '(05:25 مساءً)';
}
