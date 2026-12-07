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
    this.doctorId = '',
  });

  /// uid الدكتور اللي المريض مستني عنده (لو متسجل). القديم من غير doctorId
  /// بيتفلتر بالاسم.
  final String doctorId;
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
      doctorId: m['doctorId']?.toString().trim() ?? '',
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
        if (doctorId.isNotEmpty) 'doctorId': doctorId,
        'joinedAt': joinedAt?.toIso8601String(),
      };

  static String _norm(String s) => s
      .replaceAll(RegExp(r'^(د\.|دكتورة|دكتور|dr\.?)\s*', caseSensitive: false), '')
      .trim()
      .toLowerCase();

  /// الـ uid من غير بادئة 'doctor:' — نفس منطق
  /// ClinicSyncService.queueDoctorKey. الطلب جاي من كتالوج الدكتور بـ
  /// 'doctor:<uid>'، والربط بين المساعدة ودكتورها بيتحفظ بالـ uid الخام،
  /// فالمقارنة الخام كانت بترجّع false والطلب يتخفي.
  static String _normId(String? s) {
    final v = (s ?? '').trim();
    return v.startsWith('doctor:') ? v.substring(7).trim() : v;
  }

  /// هل المريض ده مستني عند دكتور المساعدة؟ بالـ uid لو متسجل على الطلب
  /// (بأي شكل من الاتنين: 'doctor:<uid>' أو '<uid>')، وإلا بمطابقة اسم
  /// الدكتور (الطلبات القديمة). مفيش دكتور مرتبط بالحساب ← الكل ظاهر.
  bool belongsToDoctor({required String? myDoctorId, required String? myDoctorName}) {
    final id = _normId(myDoctorId);
    final name = _norm(myDoctorName ?? '');
    if (id.isEmpty && name.isEmpty) return true;
    if (doctorId.isNotEmpty) {
      if (id.isEmpty) return true;
      return _normId(doctorId) == id;
    }
    if (name.isEmpty) return true;
    final mine = _norm(doctorName);
    return mine.isNotEmpty && (mine == name || mine.contains(name) || name.contains(mine));
  }

  /// مرضى قائمة انتظار دكتور المساعدة بالترتيب اللي دخلوا بيه.
  static List<WaitlistEntryModel> loadAll() {
    final raw = HiveService.box(HiveService.appointments).get(_key);
    if (raw is! List) return const [];
    final myId = HiveService.assistantDoctorId;
    final myName = HiveService.assistantDoctorName;
    final list = <WaitlistEntryModel>[
      for (final e in raw)
        if (e is Map)
          if (WaitlistEntryModel.fromMap(e)
              .belongsToDoctor(myDoctorId: myId, myDoctorName: myName))
            WaitlistEntryModel.fromMap(e),
    ];
    // الترتيب: الأقدم في القائمة الأول (FIFO) بـ joinedAt. اللي من غير وقت
    // يروح الآخر عشان ميزاحمش اللي وقته معروف، والترتيب بينهم يفضل زي ما هو.
    list.sort((a, b) {
      final ta = a.joinedAt;
      final tb = b.joinedAt;
      if (ta == null && tb == null) return 0;
      if (ta == null) return 1;
      if (tb == null) return -1;
      return ta.compareTo(tb);
    });
    return list;
  }

  @override
  List<Object?> get props => [patientName, doctorName, date, consultationType, joinedAt, doctorId];
}
