import 'package:hive_flutter/hive_flutter.dart';

import '../../features/patient/models/medical_record_model.dart';
import '../../features/patient/models/patient_model.dart';
import '../constants/user_role.dart';

/// Local database (Hive). Call [init] once in main() before runApp.
///
/// Models are stored as plain Maps (`toMap()` / `fromMap()`).
class HiveService {
  HiveService._();

  // Box names
  static const session = 'session';
  static const users = 'users';
  static const doctors = 'doctors';
  static const appointments = 'appointments';
  static const prescriptions = 'prescriptions';
  static const notifications = 'notifications';
  static const medicalRecords = 'medical_records';

  // Doctor feature boxes
  static const consultations = 'consultations';
  static const doctorDashboard = 'doctor_dashboard';
  static const clinicAssistants = 'clinic_assistants';
  static const medicineGuide = 'medicine_guide';

  // Patient feature boxes
  static const patientProfile = 'patient_profile';
  static const favoriteDoctors = 'favorite_doctors';

  /// Boxes that hold the signed-in doctor's own data.
  /// They are cleared on logout.
  static const _doctorBoxes = [
    consultations,
    doctorDashboard,
    clinicAssistants,
    medicineGuide,
  ];

  static Future<void> init() async {
    await Hive.initFlutter();

    for (final name in [
      session,
      users,
      doctors,
      appointments,
      prescriptions,
      notifications,
      medicalRecords,
      ..._doctorBoxes,
      patientProfile,
      favoriteDoctors,
    ]) {
      await Hive.openBox(name);
    }
  }

  static Box box(String name) => Hive.box(name);

  // ── Session ─────────────────────────────────────────────

  static const _roleKey = 'role';

  /// Saved role, or null on first launch / after logout.
  static UserRole? get role =>
      UserRole.parse(box(session).get(_roleKey) as String?);

  static Future<void> saveRole(UserRole role) =>
      box(session).put(_roleKey, role.name);

  // ── Remember me ─────────────────────────────────────────

  static const _rememberKey = 'remember';

  static bool get remember =>
      box(session).get(_rememberKey, defaultValue: false) as bool;

  static Future<void> saveRemember(bool value) =>
      box(session).put(_rememberKey, value);

  // ── API token ───────────────────────────────────────────

  static const _tokenKey = 'access_token';

  static String? get accessToken => box(session).get(_tokenKey) as String?;

  static Future<void> saveToken(String token) =>
      box(session).put(_tokenKey, token);

  // ── Logout ──────────────────────────────────────────────

  static Future<void> logout() async {
    await box(session).delete(_roleKey);
    await box(session).delete(_tokenKey);
    await box(session).delete(_rememberKey);

    await box(users).clear();
    // Clear doctor's private data.
    for (final name in _doctorBoxes) {
      await box(name).clear();
    }
  }

  // ── Patient ─────────────────────────────────────────────
  // Logout does NOT delete the patient data below.

  // Patient profile → box: patientProfile, key: 'profile'
  static const _profileKey = 'profile';

  /// Saved profile, or null if nothing was saved yet.
  static PatientProfileModel? getPatientProfile() {
    final data = box(patientProfile).get(_profileKey);
    if (data == null) return null;
    return PatientProfileModel.fromMap(Map<String, dynamic>.from(data));
  }

  /// Adds the profile the first time, and overwrites it after that (edit).
  static Future<void> savePatientProfile(PatientProfileModel profile) =>
      box(patientProfile).put(_profileKey, profile.toMap());

  static Future<void> deletePatientProfile() =>
      box(patientProfile).delete(_profileKey);

  // Medical records → box: medicalRecords, key: 'records' (a list of Maps)
  static const _recordsKey = 'records';

  /// Saved records, or null if they were never saved (first app run).
  static List<MedicalRecordModel>? getMedicalRecords() {
    final data = box(medicalRecords).get(_recordsKey);
    if (data == null) return null;
    return (data as List)
        .map((item) =>
            MedicalRecordModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<void> saveMedicalRecords(List<MedicalRecordModel> records) =>
      box(medicalRecords)
          .put(_recordsKey, records.map((r) => r.toMap()).toList());

  static Future<void> addMedicalRecord(MedicalRecordModel record) =>
      saveMedicalRecords([record, ...?getMedicalRecords()]);

  static Future<void> deleteMedicalRecord(String id) => saveMedicalRecords(
      (getMedicalRecords() ?? []).where((r) => r.id != id).toList());

  // Favourite doctors → box: favoriteDoctors, key: 'ids'
  static const _favoritesKey = 'ids';

  static Set<String> getFavoriteDoctorIds() {
    final data = box(favoriteDoctors).get(_favoritesKey);
    if (data == null) return {};
    return Set<String>.from(data as List);
  }

  static Future<void> saveFavoriteDoctorIds(Set<String> ids) =>
      box(favoriteDoctors).put(_favoritesKey, ids.toList());
}
