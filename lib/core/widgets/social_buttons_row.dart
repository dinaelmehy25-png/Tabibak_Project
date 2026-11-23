import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';

/// زرار تسجيل اجتماعي واحد (أيقونة + اسم).
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.iconPath,
    this.onPressed,
  });

  final String label;
  final String iconPath;

  /// لو null الزرار بيبقى باهت (disabled).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: SvgPicture.asset(
        iconPath,
        width: 22,
        height: 22,
      ),
      // سطر واحد دايمًا، ويصغّر الخط لو المساحة ضيقة
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textSecondary,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

/// صف فيه زرار Google وزرار Facebook، بياخدوا العرض بالتساوي.
class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({
    super.key,
    this.onGoogle,
    this.onFacebook,
  });

  final VoidCallback? onGoogle;
  final VoidCallback? onFacebook;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: SocialButton(
            label: 'Google',
            iconPath: AppAssets.googleIcon,
            onPressed: onGoogle,
          ),
        ),
        Expanded(
          child: SocialButton(
            label: 'Facebook',
            iconPath: AppAssets.facebookIcon,
            onPressed: onFacebook,
          ),
        ),
      ],
    );
  }
}