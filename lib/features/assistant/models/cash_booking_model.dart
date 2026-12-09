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
