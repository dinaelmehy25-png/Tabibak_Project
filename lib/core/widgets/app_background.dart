import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Mint field with soft radial patches, used behind every screen.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: IgnorePointer(child: _Blobs())),
          child,
        ],
      ),
    );
  }
}

class _Blobs extends StatelessWidget {
  const _Blobs();

  @override
  Widget build(BuildContext context) {
    Widget blob(Alignment a, double size, Color c) => Align(
          alignment: a,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [c, c.withOpacity(0)]),
            ),
          ),
        );
    return Stack(children: [
      blob(const Alignment(1.4, -1.2), 420, AppColors.blobA),
      blob(const Alignment(-1.6, -.3), 340, AppColors.blobB),
      blob(const Alignment(1.4, 1.2), 440, AppColors.blobC),
    ]);
  }
}
