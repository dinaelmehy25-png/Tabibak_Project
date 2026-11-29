import 'package:flutter_bloc/flutter_bloc.dart';

import 'booking_state.dart';

// --- Cubit (ViewModel) ---
class BookingCubit extends Cubit<BookingState> {
  BookingCubit({double? initialAmount, String? initialDate})
      : super(BookingLoaded(
            selectedDate: initialDate ?? '17 أكتوبر',
            consultationType: 'clinic',
            totalAmount: initialAmount ?? 350.0));

  void selectDate(String date) {
    if (state is BookingLoaded) {
      final currentState = state as BookingLoaded;
      emit(currentState.copyWith(selectedDate: date, selectedTime: null));
    }
  }

  void selectTime(String time) {
    if (state is BookingLoaded) {
      final currentState = state as BookingLoaded;
      emit(currentState.copyWith(selectedTime: time));
    }
  }

  void selectConsultationType(String type, double price) {
    if (state is BookingLoaded) {
      final currentState = state as BookingLoaded;
      emit(currentState.copyWith(consultationType: type, totalAmount: price));
    }
  }
}
