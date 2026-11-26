import '../../models/doctor_model.dart';

enum DoctorProfileStatus { loading, loaded, error }

class DoctorProfileState {
  final DoctorProfileStatus status;
  final DoctorProfileModel? profile;
  final int tabIndex; // 0 = about, 1 = clinic, 2 = reviews
  final String? message;
  final bool isFavorite; // bookmark icon in the top bar

  const DoctorProfileState({
    this.status = DoctorProfileStatus.loading,
    this.profile,
    this.tabIndex = 0,
    this.message,
    this.isFavorite = false,
  });

  DoctorProfileState copyWith({
    DoctorProfileStatus? status,
    DoctorProfileModel? profile,
    int? tabIndex,
    String? message,
    bool? isFavorite,
  }) {
    return DoctorProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      tabIndex: tabIndex ?? this.tabIndex,
      message: message ?? this.message,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
