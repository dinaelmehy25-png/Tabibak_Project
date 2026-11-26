import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:tabibak/features/patient/models/appointmemt_model_demo/appointment_demo.dart';

class AmanCodeDemo {
  AmanCodeDemo._();

  static const String defaultDoctorName = AppointmentDemo.sampleDoctorName;
  static const String defaultAppointmentDate = 'السبت 12 أكتوبر';
  static const String defaultAppointmentTime = '04:30 م';
  static const String defaultReferenceNumber =
      AppointmentDemo.sampleAmanReferenceNumber;
  static const String defaultPaymentCode =
      AppointmentDemo.sampleAmanPaymentCode;

  static const Color primaryTeal = AppColors.primary;
  static const Color darkTeal = Color(0xFF113F42);
  static const Color softTealBg = Color(0xFFEAF5F5);
  static const Color screenBg = Color(0xFFF4F8F8);
  static const Color mutedText = Color(0xFF7A8B94);
  static const Color bodyText = Color(0xFF5A6B6B);
}
