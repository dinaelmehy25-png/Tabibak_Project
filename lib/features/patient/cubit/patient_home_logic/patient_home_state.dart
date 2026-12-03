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
  final String? errorMessage;

  /// عدد الإشعارات غير المقروءة (بادج الجرس في الهيدر).
  final int unreadNotifications;

  /// Patient's full name for "أهلاً بك، …" (null until the profile is saved).
  final String? patientName;

  /// مسار صورة بروفايل المريض على الموبايل (null = نعرض أول حرف من الاسم).
  final String? patientPhotoPath;

  const PatientHomeState({
    this.status = PatientHomeStatus.initial,
    this.specialties = const [],
    this.doctors = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.unreadNotifications = 0,
    this.patientName,
    this.patientPhotoPath,
  });

  PatientHomeState copyWith({
    PatientHomeStatus? status,
    List<SpecialtyModel>? specialties,
    List<DoctorModel>? doctors,
    String? searchQuery,
    String? errorMessage,
    int? unreadNotifications,
    bool clearError = false,
    String? patientName,
    String? patientPhotoPath,
  }) {
    return PatientHomeState(
      status: status ?? this.status,
      specialties: specialties ?? this.specialties,
      doctors: doctors ?? this.doctors,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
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
        errorMessage,
        unreadNotifications,
        patientName,
        patientPhotoPath,
      ];
}
