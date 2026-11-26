part of 'live_queue_cubit.dart';

@immutable
abstract class LiveQueueState {}

class LiveQueueLoading extends LiveQueueState {}

class LiveQueueLoaded extends LiveQueueState {
  final int myQueueNumber;
  final int currentInsideQueue;
  final double progressValue;

  LiveQueueLoaded({
    required this.myQueueNumber,
    required this.currentInsideQueue,
    required this.progressValue,
  });

  Null get statusMessage => null;
}
