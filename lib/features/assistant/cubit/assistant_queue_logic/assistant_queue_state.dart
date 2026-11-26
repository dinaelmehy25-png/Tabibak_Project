part of 'assistant_queue_cubit.dart';

sealed class AssistantQueueState extends Equatable {
  const AssistantQueueState();

  @override
  List<Object?> get props => [];
}

final class AssistantQueueInitial extends AssistantQueueState {
  const AssistantQueueInitial();
}

final class AssistantQueueLoading extends AssistantQueueState {
  const AssistantQueueLoading();
}

final class AssistantQueueLoaded extends AssistantQueueState {
  const AssistantQueueLoaded({
    required this.queue,
    required this.tab,
    required this.absentAlert,
    required this.now,
  });

  final QueueControlModel queue;
  final int tab; // 0 انتظار، 1 تم الكشف، 2 غائب
  final String? absentAlert; // رقم آخر غائب (لتنبيه الشاغر)، null = مخفي
  final DateTime now; // بيتحدث كل ثانية عشان عداد «الوقت المستغرق»

  @override
  List<Object?> get props => [queue, tab, absentAlert, now];
}

final class AssistantQueueFailure extends AssistantQueueState {
  const AssistantQueueFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
