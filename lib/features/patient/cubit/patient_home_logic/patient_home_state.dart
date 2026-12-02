// TODO(tabibak): implement patient_home_state

import 'package:equatable/equatable.dart';

import '../../models/doctor_directory_model.dart';
import '../../models/specialty_model.dart';

enum PatientHomeStatus {
  initial,
  loading,
  success,
  error,
}

class PatientHomeState extends Equatable {
  final PatientHomeStatus status;
  final List<SpecialtyModel> specialties;
  final List<DoctorModel> doctors;
  final String searchQuery;
  final String? selectedSpecialty;
  final Set<String> favoriteDoctorIds;
  final String? errorMessage;

  /// Patient's full name for "أهلاً بك، …" (null until the profile is saved).
  final String? patientName;

  /// مسار صورة بروفايل المريض على الموبايل (null = نعرض أول حرف من الاسم).
  final String? patientPhotoPath;

  const PatientHomeState({
    this.status = PatientHomeStatus.initial,
    this.specialties = const [],
    this.doctors = const [],
    this.searchQuery = '',
    this.selectedSpecialty,
    this.favoriteDoctorIds = const {},
    this.errorMessage,
    this.patientName,
    this.patientPhotoPath,
  });

  PatientHomeState copyWith({
    PatientHomeStatus? status,
    List<SpecialtyModel>? specialties,
    List<DoctorModel>? doctors,
    String? searchQuery,
    String? selectedSpecialty,
    bool clearSelectedSpecialty = false,
    Set<String>? favoriteDoctorIds,
    String? errorMessage,
    bool clearError = false,
    String? patientName,
    String? patientPhotoPath,
  }) {
    return PatientHomeState(
      status: status ?? this.status,
      specialties: specialties ?? this.specialties,
      doctors: doctors ?? this.doctors,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSpecialty: clearSelectedSpecialty
          ? null
          : selectedSpecialty ?? this.selectedSpecialty,
      favoriteDoctorIds: favoriteDoctorIds ?? this.favoriteDoctorIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      patientName: patientName ?? this.patientName,
      patientPhotoPath: patientPhotoPath ?? this.patientPhotoPath,
    );
  }

  @override
  List<Object?> get props => [
        status,
        specialties,
        doctors,
        searchQuery,
        selectedSpecialty,
        favoriteDoctorIds,
        errorMessage,
        patientName,
        patientPhotoPath,
      ];
}
