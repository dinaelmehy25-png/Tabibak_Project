part of 'manual_cash_booking_cubit.dart';

sealed class ManualCashBookingState extends Equatable {
  const ManualCashBookingState();

  @override
  List<Object?> get props => [];
}

final class ManualCashBookingInitial extends ManualCashBookingState {
  const ManualCashBookingInitial();
}

final class ManualCashBookingLoading extends ManualCashBookingState {
  const ManualCashBookingLoading();
}

final class ManualCashBookingReady extends ManualCashBookingState {
  const ManualCashBookingReady({
    required this.male,
    required this.type,
    required this.urgent,
    required this.done,
    required this.query,
    required this.results,
    required this.ticket,
    required this.time,
  });

  final bool male; // النوع المختار
  final int type; // 0 كشف جديد، 1 إعادة، 2 تحاليل
  final bool urgent; // حالة طارئة / أولوية دخول
  final bool done; // true = شاشة «تم الحجز وإصدار التذكرة»
  final String query; // نص البحث الحالي
  final List<PatientRecord> results; // نتائج البحث (فاضية لو الحرفين لسه)
  final int ticket; // رقم التذكرة المتوقع
  final String time; // الوقت المتوقع للدخول «05:45 م»

  @override
  List<Object?> get props => [male, type, urgent, done, query, results, ticket, time];
}

final class ManualCashBookingFailure extends ManualCashBookingState {
  const ManualCashBookingFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
