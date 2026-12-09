import 'package:firebase_auth/firebase_auth.dart';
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
  static const queue = 'queue'; // طابور اليوم (المساعد)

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
      queue,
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

  static Future<void> saveRole(UserRole role) async {
    // أي دخول جديد: لو الحساب مختلف عن آخر حساب على الجهاز، بنمسح داتا
    // المريض القديمة الأول (الخروج مش مضمون يحصل لو التطبيق اتقفل فجأة).
    await markSignedIn();
    await box(session).put(_roleKey, role.name);
  }

  // ── Remember me ─────────────────────────────────────────

  static const _rememberKey = 'remember';

  static bool get remember =>
      box(session).get(_rememberKey, defaultValue: false) as bool;

  static Future<void> saveRemember(bool value) =>
      box(session).put(_rememberKey, value);

  // ── لغة التطبيق ─────────────────────────────────────────
  // «ar» / «en». مش بتتمسح عند الخروج (تفضيل الجهاز).

  static const _languageKey = 'app_language';

  static String get appLanguage {
    final v = box(session).get(_languageKey) as String?;
    return v == 'en' ? 'en' : 'ar';
  }

  static Future<void> saveAppLanguage(String code) =>
      box(session).put(_languageKey, code);

  // ── Profile shown in headers (saved after login) ─────────────────────
  static const _nameKey = 'user_name';
  static const _clinicKey = 'clinic_name';

  static String? get userName => box(session).get(_nameKey) as String?;
  static String? get clinicName => box(session).get(_clinicKey) as String?;

  static Future<void> saveProfile(
      {required String name, String? clinic}) async {
    await box(session).put(_nameKey, name);
    if (clinic != null) await box(session).put(_clinicKey, clinic);
  }

  // ── Assistant: الطبيب المرتبط ────────────────────────────
  static const _asstDocIdKey = 'assistant_doctor_id';
  static const _asstDocNameKey = 'assistant_doctor_name';

  static String? get assistantDoctorId =>
      box(session).get(_asstDocIdKey) as String?;
  static String? get assistantDoctorName =>
      box(session).get(_asstDocNameKey) as String?;

  static Future<void> saveAssistantDoctor(
      {required String doctorId, String? doctorName}) async {
    await box(session).put(_asstDocIdKey, doctorId);
    await box(session).put(_asstDocNameKey, doctorName ?? '');
  }

  // ── API token (used by DioClient once the API is connected) ───────────
  static const _tokenKey = 'access_token';

  static String? get accessToken => box(session).get(_tokenKey) as String?;

  static Future<void> saveToken(String token) =>
      box(session).put(_tokenKey, token);

  // ── Logout ──────────────────────────────────────────────

  static Future<void> logout() async {
    await box(session).delete(_roleKey);
    await box(session).delete(_tokenKey);
    await box(session).delete(_rememberKey);
    await box(session).delete(_nameKey);
    await box(session).delete(_clinicKey);
    await box(session).delete(_asstDocIdKey);
    await box(session).delete(_asstDocNameKey);
    await box(queue).clear();

    await box(users).clear();
    // Clear doctor's private data.
    for (final name in _doctorBoxes) {
      await box(name).clear();
    }

    await clearPatientData();
  }

  // ── حساب المريض على الجهاز ──────────────────────────────

  static const _uidKey = 'uid';

  /// كل حاجة خاصة بالمريض على الجهاز: مواعيده، إشعاراته، روشتاته، سجله
  /// الطبي، ومفضلته. بتتمسح عند الخروج وعند تغيّر الحساب،
  /// عشان مريض تاني على نفس الجهاز مايشوفش داتا اللي قبله.
  /// الملف الشخصي (patientProfile) مش بيتلمس هنا: مفيش نسخة منه على السيرفر
  /// (المدينة، فصيلة الدم، الأمراض المزمنة…) فمسحه بيضيّع بيانات المريض،
  /// والتسريب مغطّى في PatientProfileCubit.syncWithCurrentUser بمقارنة الإيميل.
  static Future<void> clearPatientData() async {
    await box(appointments).clear();
    await box(notifications).clear();
    await box(prescriptions).clear();
    await box(medicalRecords).clear();
    await box(favoriteDoctors).clear();
  }

  /// بيتنادى بعد أي تسجيل دخول/تسجيل جديد: لو الـ uid مختلف عن آخر واحد
  /// استخدم الجهاز، بنمسح داتا المريض القديمة قبل ما الجديد يبدأ.
  static Future<void> markSignedIn() async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (uid.isEmpty) return;
    final last = box(session).get(_uidKey) as String?;
    if (last != null && last.isNotEmpty && last != uid) {
      await clearPatientData();
    }
    await box(session).put(_uidKey, uid);
  }

  // ── Patient ─────────────────────────────────────────────
  // داتا المريض بتتمسح عند الخروج (clearPatientData فوق)، فمريض تاني على
  // نفس الجهاز بيبدأ نضيف.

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

  /// بيضيف مستند لو مش موجود بالـ id، من غير ما يلمس الباقي.
  /// بترجّع false لو لسه مفيش قائمة محفوظة أصلاً (شاشة السجلات بتبنيها من
  /// السيرفر وبعدها بتضم الناقص) — عشان مايتكتبش [مستند] مكان القائمة.
  static Future<bool> mergeMedicalRecord(MedicalRecordModel record) async {
    final current = getMedicalRecords();
    if (current == null) return false;
    if (current.any((r) => r.id == record.id)) return false;
    await saveMedicalRecords([record, ...current]);
    return true;
  }

  /// المستندات اللي المريض مسحها بنفسه (ids) — عشان الضمّ مايرجّعهاش تاني.
  static const _deletedRecordsKey = 'records_deleted';

  static Set<String> getDeletedRecordIds() => Set<String>.from(
      (box(medicalRecords).get(_deletedRecordsKey) as List?) ?? const []);

  /// بيسجّل إن المريض مسح المستند ده بإيده.
  static Future<void> markRecordDeleted(String id) async {
    final ids = getDeletedRecordIds()..add(id);
    await box(medicalRecords).put(_deletedRecordsKey, ids.toList());
  }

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

  // ── Patient bookings, queues, payments (appointments box) ──────────────

  static const _bookingDraftKey = 'booking_draft';

  static Future<void> saveBookingDraft(Map draft) =>
      box(appointments).put(_bookingDraftKey, draft);

  static Map? getBookingDraft() =>
      box(appointments).get(_bookingDraftKey) as Map?;

  static const _upcomingAppointmentsKey = 'my_upcoming_appointments';
  static const _activeQueuesKey = 'my_active_queues';
  static const _cancelledAppointmentsKey = 'my_cancelled_appointments';
  static const _smartWaitlistKey = 'smart_waitlist';

  static List getUpcomingAppointments() {
    final raw = box(appointments).get(_upcomingAppointmentsKey);
    if (raw == null) return [];
    return List.from(raw as List);
  }

  static Future<void> saveUpcomingAppointments(List items) =>
      box(appointments).put(_upcomingAppointmentsKey, items);

  static List getActiveQueues() {
    final raw = box(appointments).get(_activeQueuesKey);
    if (raw == null) return [];
    return List.from(raw as List);
  }

  static Future<void> saveActiveQueues(List items) =>
      box(appointments).put(_activeQueuesKey, items);

  static List getCancelledAppointments() {
    final raw = box(appointments).get(_cancelledAppointmentsKey);
    if (raw == null) return [];
    return List.from(raw as List);
  }

  static Future<void> saveCancelledAppointments(List items) =>
      box(appointments).put(_cancelledAppointmentsKey, items);

  static const _queueAlertKey = 'queue_alert_enabled';
  static const _queueDelayedKey = 'queue_delayed_10m';

  static bool getQueueAlertEnabled() =>
      (box(appointments).get(_queueAlertKey) as bool?) ?? true;

  static Future<void> setQueueAlertEnabled(bool enabled) =>
      box(appointments).put(_queueAlertKey, enabled);

  static bool getQueueDelayed10Min() =>
      (box(appointments).get(_queueDelayedKey) as bool?) ?? false;

  static Future<void> setQueueDelayed10Min(bool delayed) =>
      box(appointments).put(_queueDelayedKey, delayed);

  static const _lastPaymentMethodKey = 'last_payment_method';
  static const _paymentHistoryKey = 'payment_history';
  static const _lastPaymentReceiptKey = 'last_payment_receipt';

  static String getLastPaymentMethod() =>
      (box(appointments).get(_lastPaymentMethodKey) as String?) ?? 'card';

  static Future<void> saveLastPaymentMethod(String method) =>
      box(appointments).put(_lastPaymentMethodKey, method);

  static List getPaymentHistory() {
    final raw = box(appointments).get(_paymentHistoryKey);
    if (raw == null) return [];
    return List.from(raw as List);
  }

  static Future<void> recordPaymentAttempt(Map record) async {
    final current = getPaymentHistory();
    current.add(record);
    await box(appointments).put(_paymentHistoryKey, current);
  }

  static Future<void> saveLastPaymentReceipt(Map receipt) =>
      box(appointments).put(_lastPaymentReceiptKey, receipt);

  static Map? getLastPaymentReceipt() =>
      box(appointments).get(_lastPaymentReceiptKey) as Map?;

  static Future<String> addUpcomingAppointmentFromBooking({
    required String doctorName,
    required String specialty,
    required String location,
    required String dateText,
    required String timeText,
    required double consultationFee,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final current = getUpcomingAppointments();
    current.add({
      'id': id,
      'doctorName': doctorName,
      'specialty': specialty,
      'location': location,
      'dateText': dateText,
      'timeText': timeText,
      'consultationFee': consultationFee,
      'status': 'pending',
    });
    await saveUpcomingAppointments(current);
    return id;
  }

  static Future<void> addToSmartWaitlist(Map entry) async {
    final raw = box(appointments).get(_smartWaitlistKey);
    final current = raw == null ? [] : List.from(raw as List);
    current.add(entry);
    await box(appointments).put(_smartWaitlistKey, current);
  }

  static Future<void> addActiveQueueFromWaitlist({
    required String doctorName,
    required String specialty,
    required String requestedDate,
    required double consultationFee,
  }) async {
    final current = getActiveQueues();
    current.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'doctorName': doctorName,
      'specialty': specialty,
      'requestedDate': requestedDate,
      'consultationFee': consultationFee,
      'status': 'waiting',
    });
    await saveActiveQueues(current);
  }
}
