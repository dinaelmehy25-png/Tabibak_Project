import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/role_bottom_nav.dart';
import '../cubit/doctor_profile_logic/doctor_profile_cubit.dart';
import '../cubit/patient_home_logic/patient_home_cubit.dart';
import '../models/medical_record_model.dart';
import 'doctor_profile_screen.dart';
import 'doctors_directory_screen.dart';
import 'document_preview.dart';
import 'patient_home_screen.dart';
import 'patient_medical_records_screen.dart';
import 'patient_profile_screen.dart';

/// Page navigation inside the Patient section, using GetX.
/// Kept in one place so every screen opens pages the same way.
class PatientNavigation {
  PatientNavigation._();

  /// Opens the doctor profile page. Its back arrow returns with Get.back().
  /// The Future finishes when the patient comes back.
  static Future<void> openDoctorProfile(String doctorId) async {
    await Get.to(() => BlocProvider(
          create: (_) => DoctorProfileCubit()..loadProfile(doctorId),
          child: const DoctorProfileScreen(),
        ));
  }

  /// Opens دليل الأطباء والعيادات (search + filters for all doctors).
  static void openDoctorsDirectory() {
    Get.to(() => const DoctorsDirectoryScreen());
  }

  /// Opens the preview page of an image record (معاينة المستند).
  static void openDocumentPreview(MedicalRecordModel record) {
    Get.to(() => DocumentPreviewScreen(record: record));
  }

  /// Bottom navigation tabs:
  /// 0 = الرئيسية, 1 = مواعيدي, 2 = السجل الطبي, 3 = الحساب.
  ///
  /// Home and Profile are main tabs, so they replace the current page
  /// (Get.off) instead of piling up pages. The records page has its own back
  /// arrow, so it is opened on top (Get.to).
  static void openTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        Get.off(() => BlocProvider(
              create: (_) => PatientHomeCubit()..loadHome(),
              child: const PatientHomeScreen(),
            ));
      case 2:
        Get.to(() => const PatientMedicalRecordsScreen());
      case 3:
        Get.off(() => const PatientProfileScreen());
      default:
        // "My appointments" screen is not built yet.
        AppToast.show(context, 'هذه الصفحة غير متاحة حالياً');
    }
  }
}

/// The patient bottom navigation (same look on every patient tab).
/// 0 = الرئيسية, 1 = مواعيدي, 2 = السجل الطبي, 3 = الحساب.
class PatientBottomNav extends StatelessWidget {
  const PatientBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  // `route` is only stored by RoleBottomNav; pages are opened with GetX.
  static const _items = [
    NavItem(
        label: 'الرئيسية', icon: Icons.home_outlined, route: '/patient/home'),
    NavItem(
        label: 'مواعيدي',
        icon: Icons.calendar_month_outlined,
        route: '/patient/appointments'),
    NavItem(
        label: 'السجل الطبي',
        icon: Icons.description_outlined,
        route: '/patient/records'),
    NavItem(
        label: 'الحساب', icon: Icons.person_outline, route: '/patient/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return RoleBottomNav(
      items: _items,
      currentIndex: currentIndex,
      onSelected: (index) {
        if (index == currentIndex) return; // already here
        PatientNavigation.openTab(context, index);
      },
    );
  }
}
