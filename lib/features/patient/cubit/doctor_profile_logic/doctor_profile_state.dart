import '../../models/doctor_model.dart';

enum DoctorProfileStatus { loading, loaded, error }

class DoctorProfileState {
  final DoctorProfileStatus status;
  final DoctorProfileModel? profile;
  final int tabIndex; // 0 = about, 1 = clinic
  final String? message;

  const DoctorProfileState({
    this.status = DoctorProfileStatus.loading,
    this.profile,
    this.tabIndex = 0,
    this.message,
  });

  DoctorProfileState copyWith({
    DoctorProfileStatus? status,
    DoctorProfileModel? profile,
    int? tabIndex,
    String? message,
  }) {
    return DoctorProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      tabIndex: tabIndex ?? this.tabIndex,
      message: message ?? this.message,
    );
  }
}
