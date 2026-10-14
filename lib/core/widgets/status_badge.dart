import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/text_styles.dart';

enum BadgeTone { primary, secondary, danger, muted, filled }

/// Outlined pill (white fill + currentColor border), as in the designs.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.primary});
  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final color = switch (tone) {
      BadgeTone.primary => AppColors.primary,
      BadgeTone.secondary => AppColors.secondary,
      BadgeTone.danger => AppColors.error,
      BadgeTone.muted => AppColors.textSecondary,
      BadgeTone.filled => Colors.white,
    };
    final filled = tone == BadgeTone.filled;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: filled ? AppColors.primary : color),
      ),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: color)),
    );
  }
}
