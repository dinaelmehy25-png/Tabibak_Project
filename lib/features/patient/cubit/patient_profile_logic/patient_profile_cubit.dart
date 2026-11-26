import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/file_picker_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../models/patient_model.dart';
import 'patient_profile_state.dart';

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
      PatientProfileModel? profile = HiveService.getPatientProfile();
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
        message: 'تعذر تحميل الملف الشخصي',
      ));
    }
  }

  Future<void> toggleNotifications(bool value) async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(notificationsEnabled: value));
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
      return 'تم تحديث الصورة';
    } catch (_) {
      return 'تعذر اختيار الصورة';
    }
  }

  /// Removes the profile photo (the avatar shows the first letter again).
  Future<void> removePhoto() async {
    final profile = state.profile;
    if (profile == null) return;
    await _save(profile.copyWith(clearPhoto: true));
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
