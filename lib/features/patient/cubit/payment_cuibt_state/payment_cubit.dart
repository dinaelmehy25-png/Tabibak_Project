import 'package:flutter_bloc/flutter_bloc.dart';

import 'payment_state.dart';

// --- إدارة المنطق (Cubit) ---
class PaymentCubit extends Cubit<PaymentState> {
  final double amount;

  PaymentCubit({required this.amount})
      : super(PaymentInitial(
          selectedMethod: 'card', // طريقة الدفع الافتراضية
          saveCard: true,
          consultationFee: amount,
          serviceFee: 15.0,
          totalAmount: amount + 15.0,
        ));

  // تغيير طريقة الدفع المختارة
  void selectPaymentMethod(String method) {
    if (state is PaymentInitial) {
      final currentState = state as PaymentInitial;
      emit(currentState.copyWith(selectedMethod: method));
    }
  }

  // تبديل اختيار حفظ بيانات البطاقة
  void toggleSaveCard(bool value) {
    if (state is PaymentInitial) {
      final currentState = state as PaymentInitial;
      emit(currentState.copyWith(saveCard: value));
    }
  }
}
