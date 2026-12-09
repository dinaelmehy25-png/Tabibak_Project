import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/file_picker_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../auth/models/user_model.dart';
import '../../models/patient_model.dart';
import '../medical_record_logic/medical_record_cubit.dart';
import 'patient_profile_state.dart';
import '../../../../core/localization/locale_cubit.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  PatientProfileCubit({FilePickerService? picker})
      : _picker = picker ?? FilePickerService(),
        super(const PatientProfileState());

  final FilePickerService _picker;

  /// Loads the profile saved in Hive.
  /// On the very first run nothing is saved yet, so we save the fake profile.
  /// TODO(backend): load from PatientRepository.getProfile() when the API is ready.
  Future<void> loadProfile() async {
    emit(state.copyWith(status: PatientProfileStatus.loading));
    try {
      PatientProfileModel? profile = syncWithCurrentUser();
      if (profile == null) {
        profile = PatientProfileModel.fake();
        await HiveService.savePatientProfile(profile);
      }
      if (isClosed) return; // the screen was closed while loading

      emit(state.copyWith(
        status: PatientProfileStatus.loaded,
        profile: profile,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        status: PatientProfileStatus.error,
        message: LocaleCubit.strings.couldNotLoadTheProfile,
      ));
    }
  }

  /// يرجّع بروفايل المريض الحالي ويتأكد إنه بتاع المستخدم اللي داخل.
  /// لو الإيميل المحفوظ مختلف (حساب تاني على نفس الجهاز) بيبني بروفايل جديد
  /// من بيانات التسجيل. لو مفيش مستخدم بيرجّع اللي محفوظ (أو null).
  /// الهوم والبروفايل بيستخدموا نفس الدالة عشان الاسم يطلع واحد.
  static PatientProfileModel? syncWithCurrentUser() {
    final saved = HiveService.getPatientProfile();
    final user = _currentUser();
    if (user == null) return saved;
    final same = saved != null &&
        saved.email.trim().toLowerCase() == user.email.trim().toLowerCase();
    if (same) return saved;
    final fresh = _profileFromUser(user);
    HiveService.savePatientProfile(fresh);
    return fresh;
  }

  /// المستخدم الحالي من Hive (users[uid])، أو null لو مفيش جلسة.
  static UserModel? _currentUser() {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;
      final raw = HiveService.box(HiveService.users).get(uid);
      if (raw is! Map) return null;
      return UserModel.fromMap(raw);
    } catch (_) {
      return null;
    }
  }

  /// بروفايل جديد من بيانات التسجيل: الاسم والإيميل والسن، والباقي فاضي لحد ما المريض يكمله.
  static PatientProfileModel _profileFromUser(UserModel user) {
    final now = DateTime.now();
    return PatientProfileModel(
      fullName: user.name,
      phone: '',
      email: user.email,
      birthDate: DateTime(now.year - user.age, now.month, now.day),
      city: '',
      bloodType: '',
      height: 0,
      weight: 0,
      chronicDiseases: const [],
      notificationsEnabled: true,
      language: 'العربية',
    );
  }

  Future<void> toggleNotifications(bool value) async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(notificationsEnabled: value));
  }

  /// بنحفظ الاختيار بس (العربية / English). الترجمة نفسها لسه مش متطبقة.
  Future<void> setLanguage(bool isArabic) async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(language: isArabic ? 'العربية' : 'English'));
  }

  Future<void> updatePersonalInfo({
    required String fullName,
    required String phone,
    required DateTime birthDate,
    required String city,
  }) async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(
      fullName: fullName,
      phone: phone,
      birthDate: birthDate,
      city: city,
    ));
  }

  Future<void> updateMedicalInfo({
    required String bloodType,
    required int height,
    required int weight,
    required List<String> chronicDiseases,
  }) async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(
      bloodType: bloodType,
      height: height,
      weight: weight,
      chronicDiseases: chronicDiseases,
    ));
  }

  /// Picks a new profile photo (camera or gallery) and saves it in Hive.
  /// Returns a message to show (success or error), or null if cancelled.
  Future<String?> changePhoto(ImageSource source) async {
    try {
      final result = await _picker.pickImage(source: source);
      if (result.error != null) return result.error;
      final file = result.file;
      if (file == null) return null; // user cancelled

      final profile = state.profile;
      if (profile == null) return null;
      await _save(profile.copyWith(photoPath: file.path));
      // نشر الصورة الجديدة عشان تظهر للدكتور في سجل المريض.
      MedicalRecordsCubit.pushToFirestore();
      return LocaleCubit.strings.photoUpdated;
    } catch (_) {
      return LocaleCubit.strings.couldNotPickThePhoto;
    }
  }

  /// Removes the profile photo (the avatar shows the first letter again).
  Future<void> removePhoto() async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(clearPhoto: true));
    // شيل الصورة من سجل المريض المنشور كمان.
    MedicalRecordsCubit.pushToFirestore();
  }

  /// Clears the session (role + token) only. The patient data saved in Hive
  /// (profile, records, favourites) is NOT deleted.
  Future<void> logout() async {
    await HiveService.logout();
    if (isClosed) return;
    emit(state.copyWith(status: PatientProfileStatus.loggedOut));
  }

  /// Shows the new profile right away, then saves it in Hive.
  Future<void> _save(PatientProfileModel updated) async {
    emit(state.copyWith(profile: updated));
    await HiveService.savePatientProfile(updated);
  }
}
