import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String fontAr = 'Readex Pro';
  static const String fontEn = 'Lato';

  /// Headings use Readex Pro 600.
  static const TextStyle h1 = TextStyle(
    fontFamily: fontAr, fontSize: 26, fontWeight: FontWeight.w600,
    height: 1.35, color: AppColors.textPrimary,
  );
  static const TextStyle h2 = TextStyle(
    fontFamily: fontAr, fontSize: 20, fontWeight: FontWeight.w600,
    height: 1.4, color: AppColors.textPrimary,
  );
  static const TextStyle h3 = TextStyle(
    fontFamily: fontAr, fontSize: 17, fontWeight: FontWeight.w600,
    height: 1.4, color: AppColors.primary,
  );
  static const TextStyle body = TextStyle(
    fontFamily: fontAr, fontSize: 15, height: 1.6, color: AppColors.textPrimary,
  );
  static const TextStyle bodySecondary = TextStyle(
    fontFamily: fontAr, fontSize: 14, height: 1.6, color: AppColors.textSecondary,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: fontAr, fontSize: 12, height: 1.5, color: AppColors.textSecondary,
  );
  static const TextStyle button = TextStyle(
    fontFamily: fontAr, fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white,
  );
  static const TextStyle badge = TextStyle(
    fontFamily: fontAr, fontSize: 11.5, fontWeight: FontWeight.w700,
  );

  static TextTheme get textTheme => const TextTheme(
        headlineLarge: h1,
        headlineMedium: h2,
        titleLarge: h3,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: caption,
        labelLarge: button,
      );
}
