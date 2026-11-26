import '../appointmemt_model_demo/appointment_demo.dart';

class MyAppointmentsDemo {
  MyAppointmentsDemo._();

  static List defaultUpcomingMaps() => AppointmentDemo.defaultUpcomingMaps();

  static List defaultActiveQueueMaps() =>
      AppointmentDemo.defaultActiveQueueMaps();

  static List get rescheduleDays => AppointmentDemo.rescheduleDays;

  static List get rescheduleTimes => AppointmentDemo.rescheduleTimes;
}
