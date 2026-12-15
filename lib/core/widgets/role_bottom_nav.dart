import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/text_styles.dart';

class NavItem {
  const NavItem({required this.label, required this.icon, required this.route});
  final String label;
  final IconData icon;
  final String route;
}

/// Bottom navigation used by each role shell (items differ per role).
class RoleBottomNav extends StatelessWidget {
  const RoleBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: List.generate(items.length, (i) {
            final on = i == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                      decoration: BoxDecoration(
                        color: on ? AppColors.primarySoft : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(items[i].icon,
                          color: on ? AppColors.primary : AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    // الليبل سطر واحد دايمًا: لو أطول من عرض التاب (زي
                    // «My appointments» في الإنجليزي) بنصغّره شوية بدل ما
                    // ينزل سطر تاني ويبوّظ محاذاة الأيقونات.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(items[i].label,
                            maxLines: 1,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.badge.copyWith(
                                color: on
                                    ? AppColors.primary
                                    : AppColors.textSecondary)),
                      ),
                    ),
                  ]),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
