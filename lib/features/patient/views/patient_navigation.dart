import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:tabibak/features/patient/models/booking_%20result_model_demo/booking_doctor.dart';

import '../../../core/widgets/role_bottom_nav.dart';
import '../../notifications/views/patient_notifications_screen.dart';
import '../cubit/doctor_profile_logic/doctor_profile_cubit.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/medical_record_model.dart';
import 'book_appointment_screen.dart';
import 'doctor_profile_screen.dart';
import 'doctors_directory_screen.dart';
import 'document_preview.dart';
import 'live_queue_tracking_screen.dart';
import 'my_appointments_waitlist_screen.dart';
import 'patient_home_screen.dart';
import 'patient_medical_records_screen.dart';
import 'patient_profile_screen.dart';
import '../../../l10n/app_localizations.dart';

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
  /// [specialty]: يفتح الدليل مفلتر على تخصص معيّن (من شبكة التخصصات).
  static void openDoctorsDirectory({String? specialty}) {
    Get.to(() => DoctorsDirectoryScreen(initialSpecialty: specialty));
  }

  /// Opens حجز موعد مع الدكتور المختار (من الرئيسية/الدليل/البروفايل).
  static Future<void> openBooking(BookingDoctor doctor) async {
    await Get.to(() => BookAppointmentScreen(doctor: doctor));
  }

  /// Opens مواعيدي (القادمة + قائمة الانتظار) كتبويب رئيسي.
  static void openMyAppointments() {
    Get.off(() => const MyAppointmentsScreen());
  }

  /// بعد الحجز/الدفع: بيرجع لأول صفحة (الرئيسية) ويفتح مواعيدي فوقها.
  static void openMyAppointmentsAfterFlow() {
    Get.until((route) => route.isFirst);
    Get.to(() => const MyAppointmentsScreen());
  }

  /// Opens تتبع الطابور لايف لحجز معيّن (أو آخر حجز مؤكد لو null).
  static Future<void> openLiveQueue(AppointmentModel? appointment) async {
    await Get.to(() => LiveQueueTrackingScreen(appointment: appointment));
  }

  /// Opens الإشعارات (زرار الجرس في الرئيسية).
  static void openAlerts() {
    Get.to(() => const PatientAlertsScreen());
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
        // شاشة الرئيسية بتعمل الكيوبت بتاعها جواها بنفسها
        Get.off(() => const PatientHomeScreen());
      case 1:
        Get.off(() => const MyAppointmentsScreen());
      case 2:
        Get.to(() => const PatientMedicalRecordsScreen());
      case 3:
        Get.off(() => const PatientProfileScreen());
    }
  }
}

/// The patient bottom navigation (same look on every patient tab).
/// 0 = الرئيسية, 1 = مواعيدي, 2 = السجل الطبي, 3 = الحساب.
class PatientBottomNav extends StatelessWidget {
  const PatientBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  // `route` is only stored by RoleBottomNav; pages are opened with GetX.
  static List<NavItem> _items(BuildContext context) => [
        NavItem(
            label: AppLocalizations.of(context)!.home,
            icon: Icons.home_outlined,
            route: '/patient/home'),
        NavItem(
            label: AppLocalizations.of(context)!.myAppointments,
            icon: Icons.calendar_month_outlined,
            route: '/patient/appointments'),
        NavItem(
            label: AppLocalizations.of(context)!.medicalRecord,
            icon: Icons.description_outlined,
            route: '/patient/records'),
        NavItem(
            label: AppLocalizations.of(context)!.account,
            icon: Icons.person_outline,
            route: '/patient/profile'),
      ];

  @override
  Widget build(BuildContext context) {
    return RoleBottomNav(
      items: _items(context),
      currentIndex: currentIndex,
      onSelected: (index) {
        if (index == currentIndex) return; // already here
        PatientNavigation.openTab(context, index);
      },
    );
  }
}
