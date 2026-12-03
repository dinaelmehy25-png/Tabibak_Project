import 'package:tabibak/core/services/profile_photo_helper.dart';
import 'package:tabibak/core/storage/hive_service.dart';

import 'booking_ result_model_demo/booking_demo.dart';
import 'doctor_directory_model.dart';

/// الدكاترة المنشورين من Firestore (بروفايل + جدول مواعيد).
/// بيتزامنوا لحظيًا في Hive عن طريق ClinicSyncService (مفتاح published_doctors).
/// لحد ما دكتور ينشر بياناته، كل دالة بترجع الديمو كاحتياطي.
///
/// شكل الدوكيومنت اللي الدكتور بينشره (clinics/main/doctors/{id}):
///   id, name, title, specialty, governorate, area, price, address,
///   photoBase64 (صورة البروفايل مصغّرة، أو نص فاضي لو مفيش)،
///   workingWeekdays: [6,7,1] (أرقام DateTime.weekday: الإثنين=1 .. الأحد=7),
///   slotTimes: ['04:00 م', '04:30 م', ...]
class PublishedDoctorsModel {
  PublishedDoctorsModel._();

  static const String _key = 'published_doctors';

  static const _weekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];

  static List<Map<String, dynamic>> docs() {
    final raw = HiveService.box(HiveService.appointments)
        .get(_key, defaultValue: const []);
    return [
      for (final e in List.from(raw as List))
        if (e is Map) Map<String, dynamic>.from(e),
    ];
  }

  static bool get hasPublished => docs().isNotEmpty;

  static DoctorModel _toDoctorModel(Map<String, dynamic> d, int index) =>
      DoctorModel(
        id: d['id']?.toString() ?? 'pub_$index',
        name: d['name']?.toString() ?? 'دكتور',
        title: (d['title']?.toString().trim().isNotEmpty == true)
            ? d['title'].toString()
            : (d['specialty']?.toString() ?? ''),
        specialty: d['specialty']?.toString() ?? '',
        governorate: d['governorate']?.toString() ?? '',
        area: d['area']?.toString() ?? '',
        rating: (d['rating'] as num?)?.toDouble() ?? 4.5,
        reviewsCount: (d['reviewsCount'] as num?)?.toInt() ?? 0,
        price: (d['price'] as num?)?.toInt() ?? 0,
        waitMinutes: (d['waitMinutes'] as num?)?.toInt(),
        avatarShade: index % 4,
        photoBytes: ProfilePhotoHelper.decode(d['photoBase64']?.toString()),
      );

  /// دليل الأطباء: المنشور من Firestore بس. لو مفيش دكتور منشور بيرجّع قايمة
  /// فاضية (الشاشات بتعرض «لا يوجد أطباء») — الدكاترة الوهميين اتخفوا.
  static List<DoctorModel> directoryDoctors() {
    final list = docs();
    if (list.isEmpty) return const <DoctorModel>[];
    return [for (var i = 0; i < list.length; i++) _toDoctorModel(list[i], i)];
  }

  /// دكتور واحد منشور بالـ id (لبروفايل الدكتور)، وإلا null.
  static DoctorModel? directoryDoctorById(String id) {
    for (var i = 0; i < docs().length; i++) {
      final d = docs()[i];
      if (d['id']?.toString() == id) return _toDoctorModel(d, i);
    }
    return null;
  }

  /// عنوان العيادة المنشور (لو موجود)، وإلا null.
  static String? addressOf(String doctorId) {
    for (final d in docs()) {
      if (d['id']?.toString() == doctorId) {
        final a = d['address']?.toString().trim() ?? '';
        if (a.isNotEmpty) return a;
      }
    }
    return null;
  }

  /// دوكيومنت الدكتور المنشور (بالـ id أو الاسم) — فيه الجدول.
  static Map<String, dynamic>? scheduleOf(String doctorId, String doctorName) {
    if (doctorId.isNotEmpty) {
      for (final d in docs()) {
        if (d['id']?.toString() == doctorId) return d;
      }
    }
    if (doctorName.isNotEmpty) {
      for (final d in docs()) {
        if (d['name']?.toString() == doctorName) return d;
      }
    }
    return null;
  }

  static List<String> _slotTimes(Map<String, dynamic> doc) =>
      [for (final t in (doc['slotTimes'] as List? ?? const [])) t.toString()];

  static Set<int> _weekdaySet(Map<String, dynamic> doc) => {
        for (final w in (doc['workingWeekdays'] as List? ?? const []))
          (w as num).toInt(),
      };

  static bool _worksOn(Map<String, dynamic> doc, int weekday) {
    final set = _weekdaySet(doc);
    // لو الدكتور نشر مواعيد من غير أيام شغل: اعتبره شغال كل الأيام
    return set.isEmpty ? _slotTimes(doc).isNotEmpty : set.contains(weekday);
  }

  static String fullDateOf(DateTime d) =>
      '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  /// تاريخ اليوم بصيغة ISO (yyyy-MM-dd) — بيتخزّن على الحجز عشان دوكيومنت
  /// الطابور بتاع يوم الموعد عند الدكتور يتحدد منه من غير تخمين.
  static String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

  /// تاريخ ISO المقابل لنص اليوم العربي (fullDate) المعروض في أسبوع الحجز.
  /// بيطابق على نفس المصدر (fullDateOf على 7 أيام من النهارده) اللي الشاشة
  /// عرضت منه، وبيرجّع تاريخ النهارده لو النص مش من الأسبوع المعروض
  /// (مفروض ميحصلش).
  static String dateIsoFor(String fullDate) {
    final now = DateTime.now();
    for (var i = 0; i < 7; i++) {
      final d = now.add(Duration(days: i));
      if (fullDateOf(d) == fullDate) return _iso(d);
    }
    return _iso(now);
  }

  /// أيام أسبوع الحجز: من جدول الدكتور المنشور (7 أيام من النهارده)،
  /// وإلا أيام الديمو. نفس شكل ماب الديمو عشان الشاشة متتغيرش.
  static List<dynamic> daysFor(String doctorId, String doctorName) {
    final doc = scheduleOf(doctorId, doctorName);
    if (doc == null) return BookingDemo.days;
    final slots = _slotTimes(doc).length;
    final now = DateTime.now();
    return [
      for (var i = 0; i < 7; i++)
        _dayMap(now.add(Duration(days: i)), i,
            works: _worksOn(doc, now.add(Duration(days: i)).weekday),
            slots: slots),
    ];
  }

  static Map<String, dynamic> _dayMap(DateTime d, int index,
      {required bool works, required int slots}) {
    final available = works && slots > 0;
    return {
      'day': index == 0
          ? 'اليوم'
          : (index == 1 ? 'غداً' : _weekdays[d.weekday - 1]),
      'date': d.day.toString(),
      'month': _months[d.month - 1],
      'fullDate': fullDateOf(d),
      'status': available ? '$slots متاح' : 'مكتمل',
      'availableCount': available ? slots : 0,
    };
  }

  /// مواعيد يوم معين: مواعيد الدكتور المنشورة، وإلا مواعيد الديمو.
  /// (الجريدة بتشطب الزيادة عن availableCountFor، فبيوم الراحة كله مشطوب)
  static List<dynamic> timesFor(String doctorId, String doctorName) {
    final doc = scheduleOf(doctorId, doctorName);
    if (doc == null) return BookingDemo.allTimes;
    return _slotTimes(doc);
  }

  /// عدد الأماكن المتاحة في يوم معين (0 = كل المواعيد مشطوبة).
  static int availableCountFor(
      String doctorId, String doctorName, String fullDate) {
    final doc = scheduleOf(doctorId, doctorName);
    if (doc == null) return BookingDemo.availableSlotsForDate(fullDate);
    final times = _slotTimes(doc);
    if (times.isEmpty) return 0;
    // أول كلمة في fullDate هي اسم اليوم («الخميس 22 أكتوبر»)
    final dayName = fullDate.split(' ').first;
    final weekday = _weekdays.indexOf(dayName) + 1;
    if (weekday <= 0) return times.length;
    return _worksOn(doc, weekday) ? times.length : 0;
  }

  /// أول يوم شغال قادم (شاشة الحجز بتفتح عليه)، وإلا null (تستخدم الديمو).
  static String? defaultDateFor(String doctorId, String doctorName) {
    final doc = scheduleOf(doctorId, doctorName);
    if (doc == null) return null;
    final days = daysFor(doctorId, doctorName);
    for (final d in days) {
      if (((d as Map)['availableCount'] as int) > 0) {
        return d['fullDate'] as String;
      }
    }
    return days.isNotEmpty ? (days.first as Map)['fullDate'] as String : null;
  }

  /// سطر «مواعيد العمل» في بروفايل الدكتور.
  static String workingHoursLabel(String doctorId, String doctorName) {
    final doc = scheduleOf(doctorId, doctorName);
    if (doc == null) return 'السبت إلى الأربعاء (من 04:00 م إلى 09:00 م)';
    final times = _slotTimes(doc);
    final days = _weekdaySet(doc).toList()..sort();
    final daysLabel = days.isEmpty
        ? 'يوميًا'
        : [for (final w in days) _weekdays[w - 1]].join('، ');
    if (times.isEmpty) return daysLabel;
    return '$daysLabel (من ${times.first} إلى ${times.last})';
  }
}
