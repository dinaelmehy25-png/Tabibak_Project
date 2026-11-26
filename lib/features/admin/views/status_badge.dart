import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../models/doctor_request.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final DoctorRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg, border) = switch (status) {
      DoctorRequestStatus.pending => (
      'قيد المراجعة',
      AppColors.primary,
      AppColors.primarySoft,
      AppColors.badgeBorder
      ),
      DoctorRequestStatus.approved => (
      'مقبول',
      Colors.white,
      AppColors.primary,
      AppColors.primary
      ),
      DoctorRequestStatus.rejected => (
      'مرفوض',
      AppColors.error,
      Colors.white,
      AppColors.error
      ),
      DoctorRequestStatus.suspended => (
      'موقوف',
      AppColors.error,
      Color(0xFFFDECEA),
      AppColors.error
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: fg)),
    );
  }
}
