import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PaymentDemo {
  PaymentDemo._();

  static const double defaultConsultationFee = 350.0;
  static const String sampleCardHolderName = 'AHMED HOSSAM';
  static const String defaultWalletTime = '05:00 م';

  static const Color primaryTeal = AppColors.primary;
  static const Color darkTeal = Color(0xFF113F42);
  static const Color softTealBg = Color(0xFFEAF5F5);
  static const Color screenBg = Color(0xFFF4F8F8);
  static const Color mutedText = Color(0xFF7A8B94);
  static const Color bodyText = Color(0xFF5A6B6B);
  static const Color errorRed = Color(0xFFC0392B);

  static const Map<String, String> walletLabels = {
    'vodafone': 'رقم محفظة فودافون كاش (010)',
    'instapay': 'عنوان أو رقم إنستا باي (IPA)',
    'orange': 'رقم محفظة أورانج كاش (012)',
    'etisalat': 'رقم محفظة اتصالات كاش (011)',
  };
}
