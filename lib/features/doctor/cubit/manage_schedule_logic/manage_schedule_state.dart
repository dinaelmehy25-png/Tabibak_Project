part of 'manage_schedule_cubit.dart';

enum ScheduleStatus { initial, loading, ready, failure }

class ManageScheduleState extends Equatable {
  const ManageScheduleState({
    this.status = ScheduleStatus.initial,
    this.saved,
    this.draft,
    this.saving = false,
    this.message,
    this.messageSuccess = false,
    this.messageId = 0,
  });

  final ScheduleStatus status;

  /// Last version stored in Hive.
  final ScheduleModel? saved;

  /// What the screen shows now (saved + the doctor's edits).
  final ScheduleModel? draft;

  final bool saving;

  /// One-shot text for a SnackBar. [messageId] makes equal texts fire again.
  final String? message;
  final bool messageSuccess;
  final int messageId;

  /// Unsaved edits exist.
  bool get dirty => saved != draft;

  ManageScheduleState copyWith({
    ScheduleStatus? status,
    ScheduleModel? saved,
    ScheduleModel? draft,
    bool? saving,
    String? message,
    bool? messageSuccess,
    int? messageId,
  }) {
    return ManageScheduleState(
      status: status ?? this.status,
      saved: saved ?? this.saved,
      draft: draft ?? this.draft,
      saving: saving ?? this.saving,
      message: message ?? this.message,
      messageSuccess: messageSuccess ?? this.messageSuccess,
      messageId: messageId ?? this.messageId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        saved,
        draft,
        saving,
        message,
        messageSuccess,
        messageId,
      ];
}
