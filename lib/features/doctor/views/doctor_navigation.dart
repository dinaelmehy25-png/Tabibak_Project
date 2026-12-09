import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/role_bottom_nav.dart';
import 'doctor_dashboard_screen.dart';
import 'edit_doctor_profile_screen.dart';
import 'manage_schedule_screen.dart';
import '../../../l10n/app_localizations.dart';

/// Page navigation for the Doctor section (same idea as PatientNavigation).
/// Tabs: 0 = الرئيسية, 1 = الجدول, 2 = حسابي.
/// (المساعدين اتنقلت لكارت دعوة في الهوم.)
class DoctorNavigation {
  DoctorNavigation._();

  static void openTab(int index, int currentIndex) {
    if (index == currentIndex) return;
    // Main tabs replace the current page so pages do not pile up.
    switch (index) {
      case 0:
        Get.off(() => const DoctorDashboardScreen());
      case 1:
        Get.off(() => const ManageScheduleScreen());
      case 2:
        Get.off(() => const EditDoctorProfileScreen());
    }
  }
}

/// The doctor bottom navigation (same look on every doctor tab).
class DoctorBottomNav extends StatelessWidget {
  const DoctorBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static List<NavItem> _items(BuildContext context) => [
    NavItem(
        label: AppLocalizations.of(context)!.home, icon: Icons.home_outlined, route: '/doctor/home'),
    NavItem(
        label: AppLocalizations.of(context)!.schedule,
        icon: Icons.calendar_month_outlined,
        route: '/doctor/schedule'),
    NavItem(
        label: AppLocalizations.of(context)!.myAccount,
        icon: Icons.person_outline,
        route: '/doctor/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: RoleBottomNav(
        items: _items(context),
        currentIndex: currentIndex,
        onSelected: (i) => DoctorNavigation.openTab(i, currentIndex),
      ),
    );
  }
}
