import '../../models/patient_model.dart';

enum PatientProfileStatus { loading, loaded, error, loggedOut }

class PatientProfileState {
  final PatientProfileStatus status;
  final PatientProfileModel? profile;
  final String? message;

  const PatientProfileState({
    this.status = PatientProfileStatus.loading,
    this.profile,
    this.message,
  });

  PatientProfileState copyWith({
    PatientProfileStatus? status,
    PatientProfileModel? profile,
    String? message,
  }) {
    return PatientProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      message: message ?? this.message,
    );
  }
}
