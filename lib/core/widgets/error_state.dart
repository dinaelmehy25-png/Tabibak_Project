import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/text_styles.dart';
import 'custom_button.dart';
import '../../l10n/app_localizations.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.error),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center, style: AppTextStyles.bodySecondary),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              CustomButton(
                label: AppLocalizations.of(context)!.retry,
                onPressed: onRetry,
                variant: ButtonVariant.outline,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
