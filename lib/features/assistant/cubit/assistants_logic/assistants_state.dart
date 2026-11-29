part of 'assistants_cubit.dart';

/// حالة دعوات ومساعدين الطبيب (AssistantsCubit).
class AssistantsState extends Equatable {
  const AssistantsState({
    this.invites = const [],
    this.assistants = const [],
    this.sending = false,
    this.message,
    this.messageId = 0,
    this.isError = false,
  });

  /// دعوات لسه متقبلتش (إيميلات).
  final List<AssistantInviteItem> invites;

  /// مساعدين مرتبطين بالطبيب.
  final List<LinkedAssistantItem> assistants;
  final bool sending;

  /// رسالة للمستخدم؛ [messageId] بيزيد مع كل رسالة.
  final String? message;
  final int messageId;
  final bool isError;

  AssistantsState copyWith({
    List<AssistantInviteItem>? invites,
    List<LinkedAssistantItem>? assistants,
    bool? sending,
    String? message,
    int? messageId,
    bool? isError,
  }) =>
      AssistantsState(
        invites: invites ?? this.invites,
        assistants: assistants ?? this.assistants,
        sending: sending ?? this.sending,
        message: message ?? this.message,
        messageId: messageId ?? this.messageId,
        isError: isError ?? this.isError,
      );

  @override
  List<Object?> get props =>
      [invites, assistants, sending, message, messageId, isError];
}

class AssistantInviteItem extends Equatable {
  const AssistantInviteItem({required this.email});
  final String email;
  @override
  List<Object?> get props => [email];
}

class LinkedAssistantItem extends Equatable {
  const LinkedAssistantItem(
      {required this.uid, required this.name, required this.email});
  final String uid;
  final String name;
  final String email;
  @override
  List<Object?> get props => [uid, name, email];
}