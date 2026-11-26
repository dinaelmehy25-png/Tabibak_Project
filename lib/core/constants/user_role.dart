import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/assistant/views/assistant_home_screen.dart';
import '../../features/doctor/views/doctor_dashboard_screen.dart';
import '../../features/patient/cubit/patient_home_logic/patient_home_cubit.dart';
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
  /// المريض بياخد PatientHomeCubit هنا (زي ما temp_home كان بيعمل).
  Widget get homeScreen => switch (this) {
    UserRole.patient => BlocProvider(
      create: (_) => PatientHomeCubit()..loadHome(),
      child: const PatientHomeScreen(),
    ),
    UserRole.doctor => const DoctorDashboardScreen(),
    UserRole.assistant => const AssistantHomeScreen(),
  };

  String get arabicLabel => switch (this) {
    UserRole.patient => 'مريض',
    UserRole.doctor => 'طبيب',
    UserRole.assistant => 'مساعد طبي',
  };
}

