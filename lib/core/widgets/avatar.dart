import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.size = 48, this.initials, this.image, this.verified = false});
  final double size;
  final String? initials;
  final ImageProvider? image;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySoft,
        border: Border.all(color: AppColors.primary, width: 1.5),
        image: image == null ? null : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      child: image != null
          ? null
          : Text(initials ?? '👨‍⚕️',
              style: TextStyle(
                  fontSize: initials == null ? size * .5 : size * .36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
    );
    if (!verified) return avatar;
    return Stack(clipBehavior: Clip.none, children: [
      avatar,
      PositionedDirectional(
        bottom: -2,
        end: -2,
        child: Container(
          width: size * .32,
          height: size * .32,
          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: Icon(Icons.check, size: size * .2, color: Colors.white),
        ),
      ),
    ]);
  }
}
