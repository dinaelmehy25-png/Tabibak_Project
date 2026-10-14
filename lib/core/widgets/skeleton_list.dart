import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Pulsing placeholder rows (no extra package needed).
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.count = 4, this.itemHeight = 110});
  final int count;
  final double itemHeight;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: .45, end: 1.0).animate(_c),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: widget.count,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => Container(
          height: widget.itemHeight,
          decoration: BoxDecoration(
            color: AppColors.offBackground,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
