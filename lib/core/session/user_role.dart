import '../router/routes.dart';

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

  String get homeRoute => switch (this) {
        UserRole.patient => AppRoutes.patientHome,
        UserRole.doctor => AppRoutes.doctorDashboard,
        UserRole.assistant => AppRoutes.assistantHome,
      };

  /// Route prefix used by the router guard.
  String get prefix => '/$name';

  String get arabicLabel => switch (this) {
        UserRole.patient => 'مريض',
        UserRole.doctor => 'طبيب',
        UserRole.assistant => 'مساعد طبي',
      };
}
