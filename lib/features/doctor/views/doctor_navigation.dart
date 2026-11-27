import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/role_bottom_nav.dart';
import 'doctor_dashboard_screen.dart';
import 'edit_doctor_profile_screen.dart';
import 'manage_assistants_screen.dart';
import 'manage_schedule_screen.dart';

/// Page navigation for the Doctor section (same idea as PatientNavigation).
/// Tabs: 0 = الرئيسية, 1 = الجدول, 2 = المساعدين, 3 = حسابي.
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
        Get.off(() => const ClinicAssistantsScreen());
      case 3:
        Get.off(() => const EditDoctorProfileScreen());
    }
  }
}

/// The doctor bottom navigation (same look on every doctor tab).
class DoctorBottomNav extends StatelessWidget {
  const DoctorBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _items = [
    NavItem(
        label: 'الرئيسية', icon: Icons.home_outlined, route: '/doctor/home'),
    NavItem(
        label: 'الجدول',
        icon: Icons.calendar_month_outlined,
        route: '/doctor/schedule'),
    NavItem(
        label: 'المساعدين',
        icon: Icons.support_agent_rounded,
        route: '/doctor/assistants'),
    NavItem(
        label: 'حسابي',
        icon: Icons.person_outline,
        route: '/doctor/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: RoleBottomNav(
        items: _items,
        currentIndex: currentIndex,
        onSelected: (i) => DoctorNavigation.openTab(i, currentIndex),
      ),
    );
  }
}
