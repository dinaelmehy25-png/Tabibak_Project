import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class CustomLoading extends StatelessWidget {
  const CustomLoading({
    super.key,
    this.size = 28,
    this.color = AppColors.primary,
    this.strokeWidth = 3,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
      );
}

/// Centered loader for full screens.
class FullScreenLoading extends StatelessWidget {
  const FullScreenLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CustomLoading());
}
