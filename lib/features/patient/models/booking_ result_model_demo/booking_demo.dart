class BookingDemo {
  BookingDemo._();

  static const String doctorName = 'د. أحمد حسام';
  static const String doctorSpecialty = 'استشاري أمراض القلب والأوعية الدموية';
  static const String doctorLocation = 'مدينة نصر، القاهرة';
  static const String doctorRating = '4.8';
  static const String doctorInitials = 'أح';

  static const double clinicConsultationFee = 350.0;
  static const double onlineConsultationFee = 300.0;

  static final List days = [
    {
      'day': 'اليوم',
      'date': '21',
      'month': 'أكتوبر',
      'fullDate': 'الأربعاء 21 أكتوبر',
      'status': 'مكتمل',
      'availableCount': 0,
    },
    {
      'day': 'غداً',
      'date': '22',
      'month': 'أكتوبر',
      'fullDate': 'الخميس 22 أكتوبر',
      'status': '6 متاح',
      'availableCount': 6,
    },
    {
      'day': 'الجمعة',
      'date': '23',
      'month': 'أكتوبر',
      'fullDate': 'الجمعة 23 أكتوبر',
      'status': 'مكتمل',
      'availableCount': 0,
    },
    {
      'day': 'السبت',
      'date': '24',
      'month': 'أكتوبر',
      'fullDate': 'السبت 24 أكتوبر',
      'status': '5 متاح',
      'availableCount': 5,
    },
    {
      'day': 'الأحد',
      'date': '25',
      'month': 'أكتوبر',
      'fullDate': 'الأحد 25 أكتوبر',
      'status': '8 متاح',
      'availableCount': 8,
    },
    {
      'day': 'الإثنين',
      'date': '26',
      'month': 'أكتوبر',
      'fullDate': 'الإثنين 26 أكتوبر',
      'status': '2 متاح',
      'availableCount': 2,
    },
    {
      'day': 'الثلاثاء',
      'date': '27',
      'month': 'أكتوبر',
      'fullDate': 'الثلاثاء 27 أكتوبر',
      'status': '7 متاح',
      'availableCount': 7,
    },
  ];

  static final List allTimes = [
    '04:00 م',
    '04:30 م',
    '05:00 م',
    '05:30 م',
    '06:00 م',
    '06:30 م',
    '07:00 م',
    '07:30 م',
    '08:00 م',
  ];

  static int availableSlotsForDate(String selectedDate) {
    if (selectedDate.contains('21') || selectedDate.contains('23')) {
      return 0;
    } else if (selectedDate.contains('24')) {
      return 5;
    } else if (selectedDate.contains('25')) {
      return 8;
    } else if (selectedDate.contains('26')) {
      return 2;
    } else if (selectedDate.contains('27')) {
      return 7;
    }
    return 6;
  }
}
