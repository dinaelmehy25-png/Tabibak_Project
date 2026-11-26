part of 'booking_approval_cubit.dart';

sealed class BookingApprovalState extends Equatable {
  const BookingApprovalState();

  @override
  List<Object?> get props => [];
}

final class BookingApprovalInitial extends BookingApprovalState {
  const BookingApprovalInitial();
}

final class BookingApprovalLoading extends BookingApprovalState {
  const BookingApprovalLoading();
}

final class BookingApprovalLoaded extends BookingApprovalState {
  const BookingApprovalLoaded({required this.requests, required this.tomorrow});

  final List<BookingApprovalModel> requests; // طلبات الانتظار
  final String tomorrow; // «غداً - الاثنين 24 نوفمبر 2026»

  @override
  List<Object?> get props => [requests, tomorrow];
}

final class BookingApprovalFailure extends BookingApprovalState {
  const BookingApprovalFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
