import 'package:equatable/equatable.dart';

// --- States ---
abstract class BookingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoaded extends BookingState {
  final String selectedDate;
  final String? selectedTime;
  final String consultationType; // 'clinic' or 'online'
  final double totalAmount;

  BookingLoaded({
    required this.selectedDate,
    this.selectedTime,
    required this.consultationType,
    this.totalAmount = 350.0,
  });

  BookingLoaded copyWith({
    String? selectedDate,
    String? selectedTime,
    bool clearSelectedTime = false,
    String? consultationType,
    double? totalAmount,
  }) {
    return BookingLoaded(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime:
          clearSelectedTime ? null : (selectedTime ?? this.selectedTime),
      consultationType: consultationType ?? this.consultationType,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  List<Object?> get props =>
      [selectedDate, selectedTime, consultationType, totalAmount];
}
