import 'package:equatable/equatable.dart';

import '../../../core/constants/user_role.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.age,
    required this.gender,
    required this.role,
    required this.isApproved,
    required this.createdAt,
    this.specialty,
    this.degree,
    this.licenseNumber,
    this.yearsOfExperience,
    this.syndicateCardUrl,
  });

  final String uid;
  final String name;
  final String email;
  final int age;
  final String gender;
  final UserRole role;
  final bool isApproved;
  final int createdAt;
  final String? specialty;
  final String? degree;
  final String? licenseNumber;
  final int? yearsOfExperience;
  final String? syndicateCardUrl;

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'age': age,
    'gender': gender,
    'role': role.name,
    'isApproved': isApproved,
    'createdAt': createdAt,
    'specialty': specialty,
    'degree': degree,
    'licenseNumber': licenseNumber,
    'yearsOfExperience': yearsOfExperience,
    'syndicateCardUrl': syndicateCardUrl,
  };

  factory UserModel.fromMap(Map<dynamic, dynamic> m) => UserModel(
    uid: m['uid'] as String,
    name: m['name'] as String,
    email: m['email'] as String,
    age: (m['age'] as num?)?.toInt() ?? 0,
    gender: m['gender'] as String? ?? '',
    role: UserRole.parse(m['role'] as String?) ?? UserRole.patient,
    isApproved: m['isApproved'] as bool? ?? false,
    createdAt: (m['createdAt'] as num?)?.toInt() ?? 0,
    specialty: m['specialty'] as String?,
    degree: m['degree'] as String?,
    licenseNumber: m['licenseNumber'] as String?,
    yearsOfExperience: (m['yearsOfExperience'] as num?)?.toInt(),
    syndicateCardUrl: m['syndicateCardUrl'] as String?,
  );

  UserModel copyWith({
    String? name,
    String? email,
    int? age,
    String? gender,
    bool? isApproved,
    String? specialty,
    String? degree,
    String? licenseNumber,
    int? yearsOfExperience,
    String? syndicateCardUrl,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        email: email ?? this.email,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        role: role,
        isApproved: isApproved ?? this.isApproved,
        createdAt: createdAt,
        specialty: specialty ?? this.specialty,
        degree: degree ?? this.degree,
        licenseNumber: licenseNumber ?? this.licenseNumber,
        yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
        syndicateCardUrl: syndicateCardUrl ?? this.syndicateCardUrl,
      );

  @override
  List<Object?> get props => [
    uid,
    name,
    email,
    age,
    gender,
    role,
    isApproved,
    createdAt,
    specialty,
    degree,
    licenseNumber,
    yearsOfExperience,
    syndicateCardUrl,
  ];
}