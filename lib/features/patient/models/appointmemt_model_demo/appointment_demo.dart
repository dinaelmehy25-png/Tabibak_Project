import 'package:tabibak/features/patient/models/appointmemt_model_demo/appointment_model.dart';

class AppointmentDemo {
  AppointmentDemo._();

  static const String sampleDoctorName = 'د. أحمد حسام';
  static const String sampleReferenceNumber = 'REF-2026-8492';
  static const String sampleAmanReferenceNumber = 'AMN-2026-9041';
  static const String sampleAmanPaymentCode = '774920185';
  static const String liveQueueSpecialty = 'استشاري الباطنية والسكر';
  static const String liveQueueLocation = 'شبين الكوم - برج الأطباء';

  static const int defaultMyTicketNumber = 12;
  static const int defaultCurrentServingNumber = 10;
  static const int defaultTotalTickets = 16;

  static const List availableDates = [
    'السبت 14 نوفمبر',
    'الأحد 15 نوفمبر',
    'الاثنين 16 نوفمبر',
    'الثلاثاء 17 نوفمبر',
    'الأربعاء 18 نوفمبر',
  ];

  static const List availableTimes = [
    '10:00 ص',
    '11:30 ص',
    '01:00 م',
    '03:30 م',
    '05:00 م',
    '07:00 م',
  ];

  static const List rescheduleDays = availableDates;
  static const List rescheduleTimes = availableTimes;

  static const List cancellationReasons = [
    'ظرف طارئ مفاجئ',
    'تغيير موعد العمل أو الدراسة',
    'تحسن الحالة الصحية مؤقتاً',
    'رغبة في الحجز مع طبيب آخر',
    'سبب آخر',
  ];

  static final List initialAppointments = [
    const AppointmentModel(
      id: 'apt_101',
      doctorName: 'د. أحمد حسام',
      specialty: 'استشاري الباطنية والسكر',
      location: 'شبين الكوم - برج الأطباء',
      doctorIcon: '👨‍⚕️',
      dateLabel: 'السبت 14 نوفمبر',
      timeLabel: '05:00 م',
      visitType: 'كشف',
      price: 250.0,
      status: AppointmentStatus.upcoming,
      queueNumber: '12',
      referenceNumber: sampleReferenceNumber,
      paymentCode: sampleAmanPaymentCode,
    ),
    const AppointmentModel(
      id: 'apt_102',
      doctorName: 'د. سارة منصور',
      specialty: 'أخصائية الجلدية والتجميل',
      location: 'شبين الكوم - شارع الجلاء',
      doctorIcon: '👩‍⚕️',
      dateLabel: 'الأحد 15 نوفمبر',
      timeLabel: '11:30 ص',
      visitType: 'إعادة',
      price: 150.0,
      status: AppointmentStatus.pendingPayment,
      referenceNumber: 'REF-2026-8510',
    ),
    const AppointmentModel(
      id: 'apt_103',
      doctorName: 'د. محمود عبدالعزيز',
      specialty: 'استشاري العظام والمفاصل',
      location: 'السادات - المنطقة الأولى',
      doctorIcon: '👨‍⚕️',
      dateLabel: 'الأربعاء 4 نوفمبر',
      timeLabel: '03:30 م',
      visitType: 'كشف',
      price: 300.0,
      status: AppointmentStatus.completed,
      queueNumber: '08',
      referenceNumber: 'REF-2026-8301',
    ),
    const AppointmentModel(
      id: 'apt_104',
      doctorName: 'د. هالة كمال',
      specialty: 'أخصائية طب الأطفال',
      location: 'شبين الكوم - ميدان شرف',
      doctorIcon: '👩‍⚕️',
      dateLabel: 'الثلاثاء 3 نوفمبر',
      timeLabel: '01:00 م',
      visitType: 'استشارة',
      price: 180.0,
      status: AppointmentStatus.cancelled,
      cancellationReason: 'ظرف طارئ مفاجئ',
      referenceNumber: 'REF-2026-8290',
    ),
  ];

  static AppointmentModel? findById(String id) {
    final target = id.trim();
    if (target.isEmpty) return null;
    for (final item in initialAppointments) {
      if (item is AppointmentModel && item.id == target) return item;
    }
    return null;
  }

  static List defaultUpcomingMaps() {
    return initialAppointments
        .where((a) =>
            a is AppointmentModel &&
            (a.status == AppointmentStatus.upcoming ||
                a.status == AppointmentStatus.pendingPayment))
        .map((a) => (a as AppointmentModel).toStorageMap())
        .toList();
  }

  static List defaultConfirmedMaps() {
    return initialAppointments
        .where((a) =>
            a is AppointmentModel && a.status == AppointmentStatus.upcoming)
        .map((a) => (a as AppointmentModel).toStorageMap())
        .toList();
  }

  static List defaultActiveQueueMaps() {
    return [
      {
        'id': 'q_101',
        'doctorName': sampleDoctorName,
        'specialty': liveQueueSpecialty,
        'location': liveQueueLocation,
        'myTicket': '$defaultMyTicketNumber',
        'currentTicket': '$defaultCurrentServingNumber',
        'estimatedWait': '~15 دقيقة',
        'statusLabel': 'نشط الآن',
      },
    ];
  }

  static final Map initialWaitlistEntry = {
    'id': 'wait_201',
    'doctorName': sampleDoctorName,
    'specialty': liveQueueSpecialty,
    'dateLabel': 'السبت 14 نوفمبر',
    'preferredPeriod': 'مسائي (05:00 م - 08:00 م)',
    'status': 'قيد الانتظار',
  };
}
