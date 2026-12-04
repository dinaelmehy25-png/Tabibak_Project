import 'package:equatable/equatable.dart';

/// Choices of the prescription screen.
abstract final class PrescriptionOptions {
  static const frequencies = <String>[
    'كل 6 ساعات (4 مرات يومياً)',
    'كل 8 ساعات (3 مرات يومياً)',
    'كل 12 ساعة (مرتين يومياً)',
    'كل 24 ساعة (مرة يومياً)',
    'مرة واحدة قبل النوم',
    'عند اللزوم',
  ];
  static const meals = <String>[
    'بعد الأكل 🍽️',
    'قبل الأكل 🥣',
    'عند اللزوم ⚠️',
  ];
  static const defaultTests = <String>[
    '🧪 صورة دم كاملة CBC',
    '🧪 وظائف كبد',
    '🩻 أشعة عادية على الصدر',
    '🧪 مزرعة حلق',
    '🧪 CRP',
    '🧪 وظائف كلى',
  ];
  static const maxAdviceLength = 300;
  static const maxDays = 90;
}

/// One medicine line of the prescription.
class MedicineItemModel extends Equatable {
  const MedicineItemModel({
    required this.id,
    required this.name,
    required this.frequency,
    required this.days,
    required this.meal,
    this.notes = '',
  });

  final int id; // unique inside the prescription
  final String name;
  final String frequency;
  final int days;
  final String meal;
  final String notes;

  bool get isNamed => name.trim().isNotEmpty;

  /// "لمدة يوم واحد" / "لمدة يومين" / "لمدة 5 أيام" / "لمدة 14 يوماً"
  String get durationLabel {
    if (days == 1) return 'لمدة يوم واحد';
    if (days == 2) return 'لمدة يومين';
    if (days <= 10) return 'لمدة $days أيام';
    return 'لمدة $days يوماً';
  }

  MedicineItemModel copyWith({
    String? name,
    String? frequency,
    int? days,
    String? meal,
    String? notes,
  }) =>
      MedicineItemModel(
        id: id,
        name: name ?? this.name,
        frequency: frequency ?? this.frequency,
        days: days ?? this.days,
        meal: meal ?? this.meal,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'frequency': frequency,
        'days': days,
        'meal': meal,
        'notes': notes,
      };

  factory MedicineItemModel.fromMap(Map<String, dynamic> m) => MedicineItemModel(
        id: m['id'] as int,
        name: m['name'] as String,
        frequency: m['frequency'] as String,
        days: m['days'] as int,
        meal: m['meal'] as String,
        notes: (m['notes'] as String?) ?? '',
      );

  @override
  List<Object?> get props => [id, name, frequency, days, meal, notes];
}

/// A requested lab test / X-ray (a chip on the screen).
class TestOrderModel extends Equatable {
  const TestOrderModel(this.label, {this.selected = false});

  final String label;
  final bool selected;

  TestOrderModel copyWith({bool? selected}) =>
      TestOrderModel(label, selected: selected ?? this.selected);

  Map<String, dynamic> toMap() => {'label': label, 'selected': selected};

  factory TestOrderModel.fromMap(Map<String, dynamic> m) => TestOrderModel(
        m['label'] as String,
        selected: (m['selected'] as bool?) ?? false,
      );

  @override
  List<Object?> get props => [label, selected];
}

enum PrescriptionStatus { draft, sent }

/// The electronic prescription. Stored in Hive (box `HiveService.prescriptions`):
///   draft:<doctorId>:<patientId>  -> Map   the one being written now
///   rx:<id>                       -> Map   a saved/sent prescription
///   index:<patientId>             -> List<String>  ids of the patient's prescriptions (newest first)
class PrescriptionModel extends Equatable {
  const PrescriptionModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.doctorId,
    required this.doctorName,
    required this.doctorTitle,
    required this.createdAt,
    this.diagnosis = '',
    this.medicines = const [],
    this.tests = const [],
    this.advice = '',
    this.status = PrescriptionStatus.draft,
    this.sentAt,
    this.nextMedicineId = 1,
  });

  /// A new empty prescription (tests list = the default catalog, none selected).
  factory PrescriptionModel.empty({
    required String patientId,
    required String patientName,
    required int patientAge,
    required String doctorId,
    required String doctorName,
    required String doctorTitle,
    String diagnosis = '',
  }) =>
      PrescriptionModel(
        id: 'rx-${DateTime.now().microsecondsSinceEpoch}',
        patientId: patientId,
        patientName: patientName,
        patientAge: patientAge,
        doctorId: doctorId,
        doctorName: doctorName,
        doctorTitle: doctorTitle,
        createdAt: DateTime.now(),
        diagnosis: diagnosis,
        tests: [for (final t in PrescriptionOptions.defaultTests) TestOrderModel(t)],
      );

  final String id;
  final String patientId;
  final String patientName;
  final int patientAge;
  final String doctorId;
  final String doctorName;
  final String doctorTitle; // e.g. the specialty
  final DateTime createdAt;
  final String diagnosis;
  final List<MedicineItemModel> medicines;
  final List<TestOrderModel> tests;
  final String advice;
  final PrescriptionStatus status;
  final DateTime? sentAt;
  final int nextMedicineId;

  // ── Rules / display ─────────────────────────────────────────────────────
  bool get isSent => status == PrescriptionStatus.sent;
  List<MedicineItemModel> get namedMedicines =>
      medicines.where((m) => m.isNamed).toList();
  List<TestOrderModel> get selectedTests =>
      tests.where((t) => t.selected).toList();

  /// Needs at least one medicine with a name.
  bool get canSend => namedMedicines.isNotEmpty;

  String get ageLabel => '$patientAge سنة';

  /// First letters of the first two words ("أحمد محمود" -> "أم").
  String get patientInitials => patientName
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join();

  /// "06 أكتوبر 2026"
  String get dateLabel {
    const months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    return '${createdAt.day.toString().padLeft(2, '0')} '
        '${months[createdAt.month - 1]} ${createdAt.year}';
  }

  PrescriptionModel copyWith({
    String? doctorId,
    String? doctorName,
    String? doctorTitle,
    String? diagnosis,
    List<MedicineItemModel>? medicines,
    List<TestOrderModel>? tests,
    String? advice,
    PrescriptionStatus? status,
    DateTime? sentAt,
    bool clearSentAt = false,
    int? nextMedicineId,
  }) =>
      PrescriptionModel(
        id: id,
        patientId: patientId,
        patientName: patientName,
        patientAge: patientAge,
        doctorId: doctorId ?? this.doctorId,
        doctorName: doctorName ?? this.doctorName,
        doctorTitle: doctorTitle ?? this.doctorTitle,
        createdAt: createdAt,
        diagnosis: diagnosis ?? this.diagnosis,
        medicines: medicines ?? this.medicines,
        tests: tests ?? this.tests,
        advice: advice ?? this.advice,
        status: status ?? this.status,
        sentAt: clearSentAt ? null : (sentAt ?? this.sentAt),
        nextMedicineId: nextMedicineId ?? this.nextMedicineId,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'patientAge': patientAge,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorTitle': doctorTitle,
        'createdAt': createdAt.toIso8601String(),
        'diagnosis': diagnosis,
        'medicines': medicines.map((m) => m.toMap()).toList(),
        'tests': tests.map((t) => t.toMap()).toList(),
        'advice': advice,
        'status': status.name,
        'sentAt': sentAt?.toIso8601String(),
        'nextMedicineId': nextMedicineId,
      };

  /// [m] must be a `Map<String, dynamic>`. Hive returns `Map<dynamic, dynamic>`,
  /// so convert first: `Map<String, dynamic>.from(raw as Map)`.
  factory PrescriptionModel.fromMap(Map<String, dynamic> m) => PrescriptionModel(
        id: m['id'] as String,
        patientId: m['patientId'] as String,
        patientName: m['patientName'] as String,
        patientAge: m['patientAge'] as int,
        doctorId: m['doctorId'] as String,
        doctorName: m['doctorName'] as String,
        doctorTitle: m['doctorTitle'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
        diagnosis: (m['diagnosis'] as String?) ?? '',
        medicines: ((m['medicines'] as List?) ?? const [])
            .map((e) =>
                MedicineItemModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        tests: ((m['tests'] as List?) ?? const [])
            .map((e) =>
                TestOrderModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        advice: (m['advice'] as String?) ?? '',
        status: PrescriptionStatus.values.byName(m['status'] as String),
        sentAt: m['sentAt'] == null ? null : DateTime.parse(m['sentAt'] as String),
        nextMedicineId: (m['nextMedicineId'] as int?) ?? 1,
      );

  @override
  List<Object?> get props => [
        id,
        patientId,
        patientName,
        patientAge,
        doctorId,
        doctorName,
        doctorTitle,
        createdAt,
        diagnosis,
        medicines,
        tests,
        advice,
        status,
        sentAt,
        nextMedicineId,
      ];
}
