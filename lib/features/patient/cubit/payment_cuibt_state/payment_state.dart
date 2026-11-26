import 'package:equatable/equatable.dart';

// --- حالات الـ Cubit (States) ---
abstract class PaymentState extends Equatable {
  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {
  final String selectedMethod; // 'card', 'wallet', 'aman'
  final bool saveCard;
  final double consultationFee;
  final double serviceFee;
  final double totalAmount;

  PaymentInitial({
    required this.selectedMethod,
    required this.saveCard,
    required this.consultationFee,
    required this.serviceFee,
    required this.totalAmount,
  });

  PaymentInitial copyWith({
    String? selectedMethod,
    bool? saveCard,
    double? consultationFee,
    double? serviceFee,
    double? totalAmount,
  }) {
    return PaymentInitial(
      selectedMethod: selectedMethod ?? this.selectedMethod,
      saveCard: saveCard ?? this.saveCard,
      consultationFee: consultationFee ?? this.consultationFee,
      serviceFee: serviceFee ?? this.serviceFee,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  @override
  List<Object?> get props =>
      [selectedMethod, saveCard, consultationFee, serviceFee, totalAmount];
}

class PaymentLoading extends PaymentState {}

class PaymentSuccess extends PaymentState {
  final String message;
  PaymentSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentFailure extends PaymentState {
  final String errorMessage;
  PaymentFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
