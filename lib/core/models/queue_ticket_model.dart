import 'package:equatable/equatable.dart';

enum TicketState { waiting, next, inside, done, absent }

enum PaymentKind { online, cash, none }

/// One patient ticket in the live queue (patient tracker + assistant control).
class QueueTicketModel extends Equatable {
  const QueueTicketModel({
    required this.number,
    required this.patientName,
    required this.state,
    this.payment = PaymentKind.none,
    this.arrived = false,
  });

  final int number;
  final String patientName;
  final TicketState state;
  final PaymentKind payment;
  final bool arrived;

  factory QueueTicketModel.fromJson(Map<String, dynamic> j) => QueueTicketModel(
        number: j['number'] as int,
        patientName: j['patient_name'] as String,
        state: TicketState.values.firstWhere((s) => s.name == j['state'],
            orElse: () => TicketState.waiting),
        payment: PaymentKind.values.firstWhere((p) => p.name == j['payment'],
            orElse: () => PaymentKind.none),
        arrived: j['arrived'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [number, state, payment, arrived];
}
