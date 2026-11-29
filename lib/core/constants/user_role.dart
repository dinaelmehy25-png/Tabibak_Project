import 'package:flutter/widgets.dart';

import '../../features/assistant/views/assistant_home_screen.dart';
import '../../features/doctor/views/doctor_dashboard_screen.dart';
import '../../features/patient/views/patient_home_screen.dart';

enum UserRole {
  patient,
  doctor,
  assistant;

  static UserRole? parse(String? v) {
    for (final r in UserRole.values) {
      if (r.name == v) return r;
    }
    return null;
  }

  /// الشاشة الرئيسية لكل دور: `Get.offAll(() => role.homeScreen);`
  /// شاشة المريض بتعمل الكيوبت بتاعها جواها بنفسها.
  Widget get homeScreen => switch (this) {
        UserRole.patient => const PatientHomeScreen(),
        UserRole.doctor => const DoctorDashboardScreen(),
        UserRole.assistant => const AssistantHomeScreen(),
      };

  String get arabicLabel => switch (this) {
        UserRole.patient => 'مريض',
        UserRole.doctor => 'طبيب',
        UserRole.assistant => 'مساعد طبي',
      };
}
