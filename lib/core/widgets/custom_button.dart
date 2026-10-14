import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/text_styles.dart';
import 'custom_loading.dart';

enum ButtonVariant { primary, outline, danger, soft }

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.height = 54,
    this.expanded = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double height;
  final bool expanded;
  /// Override the fill colour (e.g. AppColors.action for English auth screens).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius));

    final fg = switch (variant) {
      ButtonVariant.primary => Colors.white,
      ButtonVariant.danger => AppColors.error,
      _ => AppColors.primary,
    };
    final bg = switch (variant) {
      ButtonVariant.primary => color ?? AppColors.primary,
      ButtonVariant.soft => AppColors.primarySoft,
      _ => Colors.white,
    };
    final border = switch (variant) {
      ButtonVariant.outline => const BorderSide(color: AppColors.primary, width: 1.5),
      ButtonVariant.danger => const BorderSide(color: AppColors.error, width: 1.5),
      _ => BorderSide.none,
    };

    final child = isLoading
        ? CustomLoading(size: 22, color: fg, strokeWidth: 2.5)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button.copyWith(color: fg)),
              ),
            ],
          );

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg.withOpacity(.5),
          disabledForegroundColor: fg,
          elevation: 0,
          minimumSize: Size(expanded ? double.infinity : 0, height),
          shape: shape.copyWith(side: border),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: child,
      ),
    );
  }
}
