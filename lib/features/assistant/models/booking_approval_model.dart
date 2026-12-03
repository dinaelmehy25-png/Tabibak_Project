  import 'package:equatable/equatable.dart';

import '../../../core/services/clinic_sync_service.dart';
import '../../../core/storage/hive_service.dart';

/// طلب حجز كاش معلّق بانتظار تأكيد المساعد (بيتخزن في Firestore، وHive كاش).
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
    this.appointmentId,
    this.doctorName,
    this.date,
    this.patientKey,
    this.doctorId,
    this.dateIso,
  });

  final int id;
  final String name;
  final String meta; // «29 سنة - ذكر»
  final bool fromApp; // true: من التطبيق، false: من قائمة الانتظار
  final String time; // «05:00 م»
  final String type; // «كشف جديد» / «متابعة»
  final int price;
  final String note; // سبب الزيارة

  /// ربط بموعد المريض في التطبيق (بيتحط من شاشة الحجز) — عشان القبول/الرفض
  /// يأكد أو يلغي الموعد عند المريض ويحرر قفل المعاد.
  final String? appointmentId;
  final String? doctorName;
  final String? date;
  final String? patientKey;

  /// id الدكتور المنشور ('doctor:<uid>') وتاريخ الموعد ISO — بيحددوا
  /// دوكيومنت الطابور اللي التذكرة بتدخله عند القبول (طابور الدكتور في
  /// يوم الموعد، مش طابور عيادة واحد مشترك).
  final String? doctorId;
  final String? dateIso;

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
      appointmentId: j['appointmentId'] as String?,
      doctorName: j['doctorName'] as String?,
      date: j['date'] as String?,
      patientKey: j['patientKey'] as String?,
      doctorId: j['doctorId'] as String?,
      dateIso: j['dateIso'] as String?,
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
        'appointmentId': appointmentId,
        'doctorName': doctorName,
        'date': date,
        'patientKey': patientKey,
        'doctorId': doctorId,
        'dateIso': dateIso,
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

  /// بيحفظ محلي في Hive (الكاش) ويبعت نفس القايمة لـ Firestore عشان
  /// القبول/الرفض يظهر على كل الأجهزة.
  static Future<void> saveAll(List<BookingApprovalModel> requests) async {
    final maps = [for (final r in requests) r.toMap()];
    final before = HiveService.box(HiveService.appointments).get(_key);
    await HiveService.box(HiveService.appointments).put(_key, maps);
    // اللي اتقبل/اترفض بس بيتحذف من Firestore (بالـ id)، وباقي الطلبات
    // (حتى بتاعة دكاترة تانيين) بتفضل زي ما هي.
    await ClinicSyncService.pushBookingRequests(maps,
        removed: ClinicSyncService.removedBetween(
            before is List ? before : const [], maps));
  }

  @override
  List<Object?> get props => [
        id,
        name,
        meta,
        fromApp,
        time,
        type,
        price,
        note,
        appointmentId,
        doctorName,
        date,
        patientKey,
        doctorId,
        dateIso
      ];
}