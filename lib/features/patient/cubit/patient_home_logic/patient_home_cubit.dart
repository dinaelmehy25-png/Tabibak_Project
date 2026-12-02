import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../notifications/cubit/notifications_cubit.dart';
import '../../models/doctor_directory_model.dart';
import '../../models/published_doctors_model.dart';
import '../../models/specialty_model.dart';
import '../patient_profile_logic/patient_profile_cubit.dart';
import 'patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(const PatientHomeState());

  /// اشتراك على كاش الدكاترة المنشورين: أول ما بيانات أو صورة دكتور توصل
  /// من Firestore بتتحدث القايمة في الهوم لحظيًا من غير ما المريض يقفل
  /// الشاشة ويفتحها تاني.
  StreamSubscription<BoxEvent>? _doctorsSub;

  void _watchPublishedDoctors() {
    _doctorsSub ??= HiveService.box(HiveService.appointments)
        .watch(key: 'published_doctors')
        .listen((_) {
      if (isClosed || state.status != PatientHomeStatus.success) return;
      emit(state.copyWith(doctors: _doctors));
    });
  }

  @override
  Future<void> close() {
    _doctorsSub?.cancel();
    return super.close();
  }

  // Temporary mock data until the API is available.
  static const List<SpecialtyModel> _mockSpecialties = [
    // Same order and emojis as the design.
    SpecialtyModel(id: '1', name: 'باطنة', icon: '🫀'),
    SpecialtyModel(id: '2', name: 'عظام', icon: '🦴'),
    SpecialtyModel(id: '3', name: 'أطفال', icon: '👶'),
    SpecialtyModel(id: '4', name: 'أسنان', icon: '🦷'),
    SpecialtyModel(id: '5', name: 'رمد', icon: '👁️'),
    SpecialtyModel(id: '6', name: 'مخ وأعصاب', icon: '🧠'),
  ];

  /// Home shows the published doctors (Firestore) when any doctor published
  /// his profile; otherwise the same fake list as before.
  static List<DoctorModel> get _doctors =>
      PublishedDoctorsModel.directoryDoctors();

  Future<void> loadHome() async {
    emit(state.copyWith(
      status: PatientHomeStatus.loading,
      clearError: true,
    ));

    try {
      // فحص عروض قائمة الانتظار المنتهية عند فتح التطبيق: لو العرض اللي
      // قبلي خلّص من غير تأكيد ودوري جه، العرض يتبعت من جهازي على طول
      // (حتى لو جهاز المساعد مقفول)
      unawaited(NotificationsCubit.resumeExpiredOffers());
      // Temporary local data; replace with repository calls later.
      // Favourite doctors are saved on the phone with Hive.
      final favorites = HiveService.getFavoriteDoctorIds();
      final profile = PatientProfileCubit.syncWithCurrentUser();
      if (isClosed) return;

      emit(state.copyWith(
        status: PatientHomeStatus.success,
        specialties: _mockSpecialties,
        doctors: _doctors,
        favoriteDoctorIds: favorites,
        patientName: profile?.fullName,
        patientPhotoPath: profile?.photoPath,
        clearError: true,
      ));
      _watchPublishedDoctors();
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(
        status: PatientHomeStatus.error,
        errorMessage: 'حدث خطأ أثناء تحميل الصفحة',
      ));
    }
  }

  void searchDoctors(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void selectSpecialty(String? specialty) {
    if (specialty == null) {
      emit(state.copyWith(clearSelectedSpecialty: true));
      return;
    }

    // Tapping the selected specialty again clears the filter.
    if (state.selectedSpecialty == specialty) {
      emit(state.copyWith(clearSelectedSpecialty: true));
    } else {
      emit(state.copyWith(selectedSpecialty: specialty));
    }
  }

  Future<void> toggleFavorite(String doctorId) async {
    final updatedFavorites = Set<String>.from(state.favoriteDoctorIds);

    if (!updatedFavorites.add(doctorId)) {
      updatedFavorites.remove(doctorId);
    }

    emit(state.copyWith(
      favoriteDoctorIds: updatedFavorites,
    ));
    await HiveService.saveFavoriteDoctorIds(updatedFavorites);
  }

  /// Re-reads the favourites from Hive (e.g. after the patient changed one
  /// from the doctor profile page).
  void refreshFavorites() {
    if (isClosed) return;
    emit(state.copyWith(favoriteDoctorIds: HiveService.getFavoriteDoctorIds()));
  }

  List<DoctorModel> get filteredDoctors {
    final query = state.searchQuery.trim().toLowerCase();

    return state.doctors.where((doctor) {
      final matchesSearch = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query);

      final matchesSpecialty = state.selectedSpecialty == null ||
          doctor.specialty == state.selectedSpecialty;

      return matchesSearch && matchesSpecialty;
    }).toList();
  }

  List<DoctorModel> get topRatedDoctors {
    final result = filteredDoctors.toList();
    result.sort((a, b) => b.rating.compareTo(a.rating));
    return result;
  }
}
