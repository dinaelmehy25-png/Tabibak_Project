 part of 'assistant_home_cubit.dart';

sealed class AssistantHomeState extends Equatable {
  const AssistantHomeState();

  @override
  List<Object?> get props => [];
}

final class AssistantHomeInitial extends AssistantHomeState {
  const AssistantHomeInitial();
}

final class AssistantHomeLoading extends AssistantHomeState {
  const AssistantHomeLoading();
}

final class AssistantHomeLoaded extends AssistantHomeState {
  const AssistantHomeLoaded({
    required this.queue,
    required this.assistantName,
    required this.clinicName,
    required this.unreadNotifications,
    required this.waitlist,
    this.waitlistExpanded = false,
    this.avatarPath,
    required this.now,
  });

  final QueueControlModel queue;
  final String assistantName;
  final String clinicName;
  final int unreadNotifications;
  final List<WaitlistEntryModel> waitlist; // مرضى القائمة الذكية
  final bool waitlistExpanded; // «عرض الكل»: القايمة بتتفتح في نفس الهوم
  int get waitlistCount => waitlist.length;
  List<WaitlistEntryModel> get visibleWaitlist => waitlistExpanded ? waitlist : waitlist.take(3).toList();
  final String? avatarPath; // صورة المساعد (مسار محلي من Hive)
  final DateTime now; // بيتحدث كل دقيقة عشان «منذ X دقيقة»

  @override
  List<Object?> get props => [queue, assistantName, clinicName, unreadNotifications, waitlist, waitlistExpanded, avatarPath, now];
}

final class AssistantHomeFailure extends AssistantHomeState {
  const AssistantHomeFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}