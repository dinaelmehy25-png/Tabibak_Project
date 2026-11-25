part of 'clinic_assistants_cubit.dart';

enum ClinicAssistantsStatus { loading, loaded, failure }

class ClinicAssistantsState extends Equatable {
  const ClinicAssistantsState({
    this.status = ClinicAssistantsStatus.loading,
    this.data,
    this.secondsLeft = 0,
    this.confirmingRevokeId,
    this.message,
    this.messageId = 0,
    this.errorMessage,
  });

  final ClinicAssistantsStatus status;
  final ClinicAssistantsModel? data;

  /// الثواني المتبقية على انتهاء رمز الدعوة.
  final int secondsLeft;

  /// المساعد اللي ظاهر له تأكيد سحب الوصول (واحد في كل مرة).
  final String? confirmingRevokeId;

  /// رسالة Toast؛ [messageId] بيزيد مع كل رسالة (استخدميه في listenWhen).
  final String? message;
  final int messageId;
  final String? errorMessage;

  List<AssistantModel> get assistants => data?.assistants ?? const [];

  /// "24:00:00" — نفس تنسيق الشاشة.
  String get formattedTimeLeft {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(secondsLeft ~/ 3600)}:${two((secondsLeft % 3600) ~/ 60)}:${two(secondsLeft % 60)}';
  }

  /// أقل من ساعة على انتهاء الرمز.
  bool get isExpiringSoon => secondsLeft < 3600;

  ClinicAssistantsState copyWith({
    ClinicAssistantsStatus? status,
    ClinicAssistantsModel? data,
    int? secondsLeft,
    String? confirmingRevokeId,
    bool clearConfirming = false,
    String? message,
    String? errorMessage,
  }) =>
      ClinicAssistantsState(
        status: status ?? this.status,
        data: data ?? this.data,
        secondsLeft: secondsLeft ?? this.secondsLeft,
        confirmingRevokeId: clearConfirming
            ? null
            : (confirmingRevokeId ?? this.confirmingRevokeId),
        message: message,
        messageId: message == null ? messageId : messageId + 1,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        data,
        secondsLeft,
        confirmingRevokeId,
        message,
        messageId,
        errorMessage,
      ];
}
