import 'dart:io';

import '../../../core/constants/user_role.dart';

class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.age,
    required this.gender,
    required this.role,
    this.passcode, // assistant only
    this.specialty, // doctor only
    this.degree,
    this.licenseNumber,
    this.yearsOfExperience,
    this.syndicateCard,
  });

  final String name;
  final String email;
  final String password; // مبيتخزنش في Firestore أبدًا
  final int age;
  final String gender;
  final UserRole role;
  final String? passcode;
  final String? specialty;
  final String? degree;
  final String? licenseNumber;
  final int? yearsOfExperience;
  final File? syndicateCard;
}