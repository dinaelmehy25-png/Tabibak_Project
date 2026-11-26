part of 'prescription_cubit.dart';

enum PrescriptionLoadStatus { initial, loading, ready, failure }

class PrescriptionState extends Equatable {
  const PrescriptionState({
    this.status = PrescriptionLoadStatus.initial,
    this.prescription,
    this.message,
    this.messageId = 0,
  });

  final PrescriptionLoadStatus status;

  /// The prescription on screen (a draft, or the sent one right after sending).
  final PrescriptionModel? prescription;

  /// One-shot text for a toast. [messageId] makes equal texts fire again.
  final String? message;
  final int messageId;

  PrescriptionState copyWith({
    PrescriptionLoadStatus? status,
    PrescriptionModel? prescription,
    String? message,
    int? messageId,
  }) {
    return PrescriptionState(
      status: status ?? this.status,
      prescription: prescription ?? this.prescription,
      message: message ?? this.message,
      messageId: messageId ?? this.messageId,
    );
  }

  @override
  List<Object?> get props => [status, prescription, message, messageId];
}
