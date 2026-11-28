part of 'doctor_dashboard_cubit.dart';

enum DoctorDashboardStatus { loading, loaded, failure }

class DoctorDashboardState extends Equatable {
  const DoctorDashboardState({
    this.status = DoctorDashboardStatus.loading,
    this.dashboard,
    this.isRefreshing = false,
    this.message,
    this.messageId = 0,
    this.errorMessage,
    this.profile,
    this.photo,
  });

  final DoctorDashboardStatus status;
  final DoctorDashboardModel? dashboard;

  /// true لما بنحدّث من الـ API وإحنا عارضين بيانات الكاش.
  final bool isRefreshing;

  /// رسالة Toast؛ [messageId] بيزيد مع كل رسالة (استخدميه في listenWhen).
  final String? message;
  final int messageId;
  final String? errorMessage;

  /// بيانات الدكتور المحفوظة من شاشة تعديل البروفايل (الاسم والتخصص) وصورته.
  final DoctorProfileModel? profile;
  final Uint8List? photo;

  DoctorDashboardState copyWith({
    DoctorDashboardStatus? status,
    DoctorDashboardModel? dashboard,
    bool? isRefreshing,
    String? message,
    String? errorMessage,
    DoctorProfileModel? profile,
    Uint8List? photo,
    bool clearPhoto = false,
  }) =>
      DoctorDashboardState(
        status: status ?? this.status,
        dashboard: dashboard ?? this.dashboard,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        message: message,
        messageId: message == null ? messageId : messageId + 1,
        errorMessage: errorMessage,
        profile: profile ?? this.profile,
        photo: clearPhoto ? null : (photo ?? this.photo),
      );

  @override
  List<Object?> get props => [
        status,
        dashboard,
        isRefreshing,
        message,
        messageId,
        errorMessage,
        profile,
        photo,
      ];
}