import 'package:equatable/equatable.dart';

import 'package:tabibak/features/assistant/models/queue_control_model.dart';

/// جلسة الكشف الكاملة.
class ConsultationModel extends Equatable {
  const ConsultationModel({
    required this.id,
    required this.patient,
    required this.startedAt,
    this.notes = '',
    this.endedAt,
    this.nextPatient,
  });

  final String id;
  final ConsultationPatientModel patient;
  final DateTime startedAt;
  final String notes;
  final DateTime? endedAt;
  final NextPatientModel? nextPatient;

  bool get isFinished => endedAt != null;

  @override
  List<Object?> get props =>
      [id, patient, startedAt, notes, endedAt, nextPatient];

  /// مدة الجلسة بالثواني (لحد دلوقتي، أو لحد وقت الإنهاء).
  int durationSeconds([DateTime? now]) {
    final end = endedAt ?? now ?? DateTime.now();
    final s = end.difference(startedAt).inSeconds;
    return s < 0 ? 0 : s;
  }

  ConsultationModel copyWith({
    String? notes,
    DateTime? endedAt,
    bool clearEndedAt = false,
    NextPatientModel? nextPatient,
  }) =>
      ConsultationModel(
        id: id,
        patient: patient,
        startedAt: startedAt,
        notes: notes ?? this.notes,
        endedAt: clearEndedAt ? null : (endedAt ?? this.endedAt),
        nextPatient: nextPatient ?? this.nextPatient,
      );

  factory ConsultationModel.fromMap(Map<dynamic, dynamic> m) =>
      ConsultationModel(
        id: m['id'].toString(),
        patient: ConsultationPatientModel.fromMap(m['patient'] as Map),
        startedAt: DateTime.parse(m['started_at'] as String),
        notes: m['notes'] as String? ?? '',
        endedAt: m['ended_at'] == null
            ? null
            : DateTime.parse(m['ended_at'] as String),
        nextPatient: m['next_patient'] == null
            ? null
            : NextPatientModel.fromMap(m['next_patient'] as Map),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'patient': patient.toMap(),
        'started_at': startedAt.toIso8601String(),
        'notes': notes,
        'ended_at': endedAt?.toIso8601String(),
        'next_patient': nextPatient?.toMap(),
      };

  /// الجلسة من طابور اليوم الحقيقي: المريض الحالي هو اللي «جوه الكشف» في
  /// الطابور المشترك، والمريض التالي هو تذكرة «التالي».
  /// العمر والجنس والمؤشرات الحيوية والروشتة السابقة مش موجودين في الطابور،
  /// فبيكمّلوا من بيانات الديمو لحد ما السجل الطبي المشترك يتوصل.
  factory ConsultationModel.fromQueue(QueueControlModel q) {
    final c = q.current!;
    final demoPatient = ConsultationModel.demo().patient;
    return ConsultationModel(
      id: 'q-${c.number}',
      startedAt: c.startedAt ?? DateTime.now(),
      patient: ConsultationPatientModel(
        // id المريض = حسابه (uid) لو التذكرة جاية من حجز مسجل، وإلا رقم
        // التذكرة المؤقت — السجل الطبي والروشتة بيتقفلوا على الحساب لو موجود.
        id: (c.patientId != null && c.patientId!.isNotEmpty)
            ? c.patientId!
            : 'q-${c.number}',
        name: c.patientName,
        age: demoPatient.age,
        gender: demoPatient.gender,
        vitals: demoPatient.vitals,
        previousPrescription: demoPatient.previousPrescription,
      ),
      nextPatient: q.next == null
          ? null
          : NextPatientModel(name: q.next!.patientName, queueNumber: q.next!.number),
    );
  }

  /// بيانات تجريبية مطابقة للي في الشاشة (لحد ما الـ API يتوصل).
  factory ConsultationModel.demo({DateTime? now}) {
    final t = now ?? DateTime.now();
    return ConsultationModel(
      id: 'demo-1',
      startedAt: t.subtract(const Duration(seconds: 525)),
      patient: const ConsultationPatientModel(
        id: 'p-1',
        name: 'أحمد محمود',
        age: 38,
        gender: 'ذكر',
        vitals: [
          VitalSignModel(
              icon: '🩸', label: 'ضغط الدم', value: '120/80', unit: 'mmHg'),
          VitalSignModel(icon: '⚖️', label: 'الوزن', value: '78', unit: 'كجم'),
          VitalSignModel(
              icon: '🍬',
              label: 'السكر العشوائي',
              value: '110',
              unit: 'mg/dL'),
        ],
        previousPrescription: PreviousPrescriptionModel(
          issuedLabel: 'منذ 3 أسابيع',
          doctorName: 'د. محمد السيد',
          medicines: [
            ConsultationMedicine(
                name: 'Augmentin 1g', directions: 'قرص كل 12 ساعة · 7 أيام'),
            ConsultationMedicine(
                name: 'Cataflam 50mg', directions: 'قرص بعد الأكل عند اللزوم'),
          ],
        ),
      ),
      nextPatient: const NextPatientModel(name: 'سارة علي', queueNumber: 4),
    );
  }
}

/// دواء داخل روشتة (الاسم + طريقة الاستخدام).
class ConsultationMedicine extends Equatable {
  const ConsultationMedicine({required this.name, required this.directions});

  final String name;
  final String directions;

  factory ConsultationMedicine.fromMap(Map<dynamic, dynamic> m) =>
      ConsultationMedicine(
        name: m['name'] as String? ?? '',
        directions: m['directions'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {'name': name, 'directions': directions};

  @override
  List<Object?> get props => [name, directions];
}

/// المريض اللي جوه الكشف دلوقتي.
class ConsultationPatientModel extends Equatable {
  const ConsultationPatientModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.vitals = const [],
    this.previousPrescription,
  });

  final String id;
  final String name;
  final int age;

  /// "ذكر" / "أنثى".
  final String gender;
  final List<VitalSignModel> vitals;
  final PreviousPrescriptionModel? previousPrescription;

  /// أول حرفين من الاسم للأفاتار (أحمد محمود -> أم).
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return parts.first.substring(0, 1) + parts[1].substring(0, 1);
  }

  factory ConsultationPatientModel.fromMap(Map<dynamic, dynamic> m) =>
      ConsultationPatientModel(
        id: m['id'].toString(),
        name: m['name'] as String? ?? '',
        age: m['age'] as int? ?? 0,
        gender: m['gender'] as String? ?? '',
        vitals: ((m['vitals'] as List?) ?? const [])
            .map((e) => VitalSignModel.fromMap(e as Map))
            .toList(),
        previousPrescription: m['previous_prescription'] == null
            ? null
            : PreviousPrescriptionModel.fromMap(
                m['previous_prescription'] as Map),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'vitals': vitals.map((e) => e.toMap()).toList(),
        'previous_prescription': previousPrescription?.toMap(),
      };

  @override
  List<Object?> get props => [id, name, age, gender, vitals, previousPrescription];
}

/// المريض التالي في الطابور (بيظهر بعد إنهاء الجلسة).
class NextPatientModel extends Equatable {
  const NextPatientModel({required this.name, required this.queueNumber});

  final String name;
  final int queueNumber;

  factory NextPatientModel.fromMap(Map<dynamic, dynamic> m) => NextPatientModel(
        name: m['name'] as String? ?? '',
        queueNumber: m['queue_number'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {'name': name, 'queue_number': queueNumber};

  @override
  List<Object?> get props => [name, queueNumber];
}

/// آخر روشتة اتصرفت للمريض.
class PreviousPrescriptionModel extends Equatable {
  const PreviousPrescriptionModel({
    required this.issuedLabel,
    required this.doctorName,
    required this.medicines,
  });

  /// مثال: "منذ 3 أسابيع".
  final String issuedLabel;
  final String doctorName;
  final List<ConsultationMedicine> medicines;

  /// النص اللي بيظهر فوق الأدوية: "منذ 3 أسابيع · د. محمد السيد".
  String get headline => '$issuedLabel · $doctorName';

  factory PreviousPrescriptionModel.fromMap(Map<dynamic, dynamic> m) =>
      PreviousPrescriptionModel(
        issuedLabel: m['issued_label'] as String? ?? '',
        doctorName: m['doctor_name'] as String? ?? '',
        medicines: ((m['medicines'] as List?) ?? const [])
            .map((e) => ConsultationMedicine.fromMap(e as Map))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'issued_label': issuedLabel,
        'doctor_name': doctorName,
        'medicines': medicines.map((e) => e.toMap()).toList(),
      };

  @override
  List<Object?> get props => [issuedLabel, doctorName, medicines];
}

/// مؤشر حيوي واحد (ضغط، وزن، سكر...).
class VitalSignModel extends Equatable {
  const VitalSignModel({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final String icon;
  final String label;
  final String value;
  final String unit;

  factory VitalSignModel.fromMap(Map<dynamic, dynamic> m) => VitalSignModel(
        icon: m['icon'] as String? ?? '',
        label: m['label'] as String? ?? '',
        value: m['value'] as String? ?? '',
        unit: m['unit'] as String? ?? '',
      );

  Map<String, dynamic> toMap() =>
      {'icon': icon, 'label': label, 'value': value, 'unit': unit};

  @override
  List<Object?> get props => [icon, label, value, unit];
}