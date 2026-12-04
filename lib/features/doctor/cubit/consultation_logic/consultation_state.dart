part of 'consultation_cubit.dart';

enum ConsultationStatus { loading, active, finished, failure, empty }

class ConsultationState extends Equatable {
  const ConsultationState({
    this.status = ConsultationStatus.loading,
    this.consultation,
    this.elapsedSeconds = 0,
    this.prescriptionDraft = const [],
    this.isPrescriptionRepeated = false,
    this.message,
    this.messageId = 0,
    this.errorMessage,
  });

  final ConsultationStatus status;
  final ConsultationModel? consultation;
  final int elapsedSeconds;

  /// الأدوية اللي اتضافت للروشتة الحالية (مثلاً من "إعادة تكرار الروشتة").
  final List<ConsultationMedicine> prescriptionDraft;
  final bool isPrescriptionRepeated;

  /// رسالة سريعة للـ Toast. الـ [messageId] بيزيد كل مرة عشان نفس الرسالة
  /// تتعرض تاني (استخدميه مع BlocListener + listenWhen).
  final String? message;
  final int messageId;
  final String? errorMessage;

  /// "09:45" — نفس تنسيق الشاشة.
  String get formattedTime {
    final m = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get isFinished => status == ConsultationStatus.finished;

  ConsultationState copyWith({
    ConsultationStatus? status,
    ConsultationModel? consultation,
    int? elapsedSeconds,
    List<ConsultationMedicine>? prescriptionDraft,
    bool? isPrescriptionRepeated,
    String? message,
    String? errorMessage,
  }) =>
      ConsultationState(
        status: status ?? this.status,
        consultation: consultation ?? this.consultation,
        elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
        prescriptionDraft: prescriptionDraft ?? this.prescriptionDraft,
        isPrescriptionRepeated:
            isPrescriptionRepeated ?? this.isPrescriptionRepeated,
        message: message,
        messageId: message == null ? messageId : messageId + 1,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        consultation,
        elapsedSeconds,
        prescriptionDraft,
        isPrescriptionRepeated,
        message,
        messageId,
        errorMessage,
      ];
}
