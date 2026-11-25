import 'package:equatable/equatable.dart';

/// Short patient info shown on top of the medical record screen.
class PatientBriefModel extends Equatable {
  const PatientBriefModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.conditions = const [],
    this.allergies = const [],
  });

  final String id;
  final String name;
  final int age;
  final String gender;
  final List<String> conditions;
  final List<String> allergies;

  /// "38 سنة - ذكر"
  String get ageGender => '$age سنة - $gender';

  /// First letters of the first two words ("أحمد محمود" -> "أم").
  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'conditions': conditions,
        'allergies': allergies,
      };

  factory PatientBriefModel.fromMap(Map<String, dynamic> m) => PatientBriefModel(
        id: m['id'] as String,
        name: m['name'] as String,
        age: m['age'] as int,
        gender: m['gender'] as String,
        conditions: List<String>.from((m['conditions'] as List?) ?? const []),
        allergies: List<String>.from((m['allergies'] as List?) ?? const []),
      );

  @override
  List<Object?> get props => [id, name, age, gender, conditions, allergies];
}
