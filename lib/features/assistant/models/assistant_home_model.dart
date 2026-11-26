import 'package:equatable/equatable.dart';

import '../../../core/storage/hive_service.dart';

/// موديل شاشة الهوم: حاليًا مريض القائمة الذكية. أي بيانات تانية للهوم تتضاف هنا.
/// مريض في القائمة الذكية (مستني شاغر أو إلغاء). تطبيق المريض بيكتبها في box المواعيد
/// تحت المفتاح smart_waitlist كـ List من Maps: doctorName, date, consultationType, joinedAt
/// (وpatientName لو اتضاف). لو الاسم مش موجود بنعرض «مريض».
class WaitlistEntryModel extends Equatable {
  const WaitlistEntryModel({
    required this.patientName,
    required this.doctorName,
    required this.date,
    required this.consultationType,
    this.joinedAt,
  });

  final String patientName;
  final String doctorName;
  final String date;
  final String consultationType;
  final DateTime? joinedAt;

  static const _key = 'smart_waitlist';

  factory WaitlistEntryModel.fromMap(Map<dynamic, dynamic> m) {
    final name = (m['patientName'] as String?)?.trim() ?? '';
    final joined = m['joinedAt'];
    return WaitlistEntryModel(
      patientName: name.isEmpty ? 'مريض' : name,
      doctorName: (m['doctorName'] as String?)?.trim() ?? '',
      date: m['date']?.toString() ?? '',
      consultationType: (m['consultationType'] as String?)?.trim() ?? '',
      joinedAt: joined is int
          ? DateTime.fromMillisecondsSinceEpoch(joined)
          : joined is String
              ? DateTime.tryParse(joined)
              : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'patientName': patientName,
        'doctorName': doctorName,
        'date': date,
        'consultationType': consultationType,
        'joinedAt': joinedAt?.toIso8601String(),
      };

  /// كل المرضى بالترتيب اللي دخلوا بيه.
  static List<WaitlistEntryModel> loadAll() {
    final raw = HiveService.box(HiveService.appointments).get(_key);
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map) WaitlistEntryModel.fromMap(e),
    ];
  }

  @override
  List<Object?> get props => [patientName, doctorName, date, consultationType, joinedAt];
}
