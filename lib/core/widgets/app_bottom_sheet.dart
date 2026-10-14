import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/text_styles.dart';

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required String title,
  String? message,
  required List<Widget> actions,
  Widget? body,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    barrierColor: AppColors.overlay,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message, style: AppTextStyles.bodySecondary),
          ],
          if (body != null) ...[const SizedBox(height: 12), body],
          const SizedBox(height: 18),
          for (final a in actions) ...[a, const SizedBox(height: 8)],
        ],
      ),
    ),
  );
}
