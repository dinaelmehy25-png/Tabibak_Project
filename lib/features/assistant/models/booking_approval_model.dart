import 'package:equatable/equatable.dart';

import '../../../core/storage/hive_service.dart';

/// طلب حجز كاش معلّق بانتظار تأكيد المساعد (بيتخزن في Hive كـ Map).
class BookingApprovalModel extends Equatable {
  const BookingApprovalModel({
    required this.id,
    required this.name,
    required this.meta,
    required this.fromApp,
    required this.time,
    required this.type,
    required this.price,
    required this.note,
  });

  final int id;
  final String name;
  final String meta; // «29 سنة - ذكر»
  final bool fromApp; // true: من التطبيق، false: من قائمة الانتظار
  final String time; // «05:00 م»
  final String type; // «كشف جديد» / «متابعة»
  final int price;
  final String note; // سبب الزيارة

  factory BookingApprovalModel.fromMap(Map m) {
    final j = Map<String, dynamic>.from(m);
    return BookingApprovalModel(
      id: j['id'] as int,
      name: j['name'] as String,
      meta: j['meta'] as String? ?? '',
      fromApp: j['from_app'] as bool? ?? true,
      time: j['time'] as String? ?? '',
      type: j['type'] as String? ?? 'كشف جديد',
      price: j['price'] as int? ?? 0,
      note: j['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'meta': meta,
        'from_app': fromApp,
        'time': time,
        'type': type,
        'price': price,
        'note': note,
      };

  // ───────────── Hive ─────────────
  // بنخزن الطلبات في box المواعيد الموجود تحت مفتاح ثابت، فمفيش box جديد.

  static const _key = 'cash_approval_requests';

  /// طلبات الانتظار من Hive (null لو لسه مفيش).
  static List<BookingApprovalModel>? load() {
    final raw = HiveService.box(HiveService.appointments).get(_key);
    if (raw is! List) return null;
    return [for (final e in raw) BookingApprovalModel.fromMap(e as Map)];
  }

  static Future<void> saveAll(List<BookingApprovalModel> requests) =>
      HiveService.box(HiveService.appointments)
          .put(_key, [for (final r in requests) r.toMap()]);

  /// بيانات تجريبية لحد ما الـ backend يتوصل.
  static List<BookingApprovalModel> sample() => const [
        BookingApprovalModel(
            id: 1, name: 'عمر خالد الجمال', meta: '29 سنة - ذكر', fromApp: true,
            time: '05:00 م', type: 'كشف جديد', price: 350,
            note: 'معاينة نتائج تحليل السكر والضغط'),
        BookingApprovalModel(
            id: 2, name: 'هدى محمد سليم', meta: '35 سنة - أنثى', fromApp: false,
            time: '05:30 م', type: 'متابعة', price: 200,
            note: 'متابعة بعد جلسات العلاج الطبيعي'),
        BookingApprovalModel(
            id: 3, name: 'ياسر فؤاد منصور', meta: '51 سنة - ذكر', fromApp: true,
            time: '06:00 م', type: 'كشف جديد', price: 350,
            note: 'آلام متكررة في الصدر عند المجهود'),
        BookingApprovalModel(
            id: 4, name: 'نورهان عصام', meta: '24 سنة - أنثى', fromApp: true,
            time: '06:30 م', type: 'كشف جديد', price: 350,
            note: 'دوخة وإرهاق منذ أسبوعين'),
        BookingApprovalModel(
            id: 5, name: 'مصطفى حسني', meta: '62 سنة - ذكر', fromApp: false,
            time: '07:00 م', type: 'متابعة', price: 200,
            note: 'مراجعة جرعات أدوية الضغط'),
      ];

  @override
  List<Object?> get props => [id, name, meta, fromApp, time, type, price, note];
}
