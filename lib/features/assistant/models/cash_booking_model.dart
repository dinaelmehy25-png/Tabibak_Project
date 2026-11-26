import 'package:equatable/equatable.dart';

import '../../../core/storage/hive_service.dart';

/// عملية تحصيل كاش واحدة (كشف اتدفع بالعيادة). بيتخزن في Hive كـ Map.
class CashBookingModel extends Equatable {
  const CashBookingModel({
    required this.number,
    required this.patientName,
    required this.time,
    required this.visitType,
    required this.amount,
  });

  final int number; // رقم التذكرة
  final String patientName;
  final String time; // «04:05 م»
  final String visitType; // «كشف جديد» / «إعادة / استشارة»
  final int amount;

  factory CashBookingModel.fromMap(Map m) {
    final j = Map<String, dynamic>.from(m);
    return CashBookingModel(
      number: j['number'] as int,
      patientName: j['patient_name'] as String,
      time: j['time'] as String? ?? '',
      visitType: j['visit_type'] as String? ?? 'كشف جديد',
      amount: j['amount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'number': number,
        'patient_name': patientName,
        'time': time,
        'visit_type': visitType,
        'amount': amount,
      };

  // ───────────── بيانات تجريبية ─────────────

  static const _names = [
    'ليلى حسين', 'كريم عادل', 'نادية سمير', 'هدى مصطفى',
    'خالد حسن', 'سلمى إبراهيم', 'يوسف رمضان', 'منى محمود'
  ];

  /// «04:05 م» من عدد الدقايق.
  static String _fmtTime(int minutes) {
    final h = (minutes ~/ 60) % 12 == 0 ? 12 : (minutes ~/ 60) % 12;
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '${h.toString().padLeft(2, '0')}:$m ${minutes ~/ 60 >= 12 ? 'م' : 'ص'}';
  }

  /// عمليات يوم معيّن: بتتولد حسب اليوم لحد ما الـ backend يجهز.
  /// النهارده: 8 كشوفات × 350 = 2,800 (زي لوحة المساعد).
  static List<CashBookingModel> sampleOps(DateTime day, DateTime today) {
    final isToday = day == today;
    final n = isToday ? 8 : 5 + day.day % 4;
    final off = isToday ? 0 : day.day;
    return [
      for (var i = 0; i < n; i++)
        CashBookingModel(
          number: n - i,
          patientName: _names[(i + off) % _names.length],
          time: _fmtTime(965 - i * 15),
          visitType: (!isToday && i % 3 == 2) ? 'إعادة / استشارة' : 'كشف جديد',
          amount: (!isToday && i % 3 == 2) ? 150 : 350,
        ),
    ];
  }

  // ───────────── تسوية الخزينة (Hive) ─────────────
  // الأيام اللي اتسوّت بنخزنها في box الطابور الموجود تحت مفتاح ثابت،
  // فمفيش box جديد.

  static const _settlementsKey = 'cash_settlements';

  /// مفتاح اليوم بصيغة «yyyy-M-d».
  static String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// مفاتيح الأيام اللي اتسوّت.
  static Set<String> loadSettledDays() {
    final raw = HiveService.box(HiveService.queue).get(_settlementsKey);
    return raw is List ? raw.map((e) => '$e').toSet() : {};
  }

  static Future<void> saveSettledDays(Set<String> days) =>
      HiveService.box(HiveService.queue).put(_settlementsKey, days.toList());

  @override
  List<Object?> get props => [number, patientName, time, visitType, amount];
}
