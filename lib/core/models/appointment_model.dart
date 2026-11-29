import 'package:equatable/equatable.dart';

enum AppointmentStatus { confirmed, pendingPayment, completed, cancelled }

/// Shared by patient (my appointments), doctor and assistant (approvals).
class AppointmentModel extends Equatable {
  const AppointmentModel({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.address,
    required this.dateTime,
    required this.status,
    this.queueNumber,
    this.queueTotal,
  });

  final String id;
  final String doctorName;
  final String specialty;
  final String address;
  final DateTime dateTime;
  final AppointmentStatus status;
  final int? queueNumber;
  final int? queueTotal;

  factory AppointmentModel.fromJson(Map<String, dynamic> j) => AppointmentModel(
        id: j['id'].toString(),
        doctorName: j['doctor_name'] as String,
        specialty: j['specialty'] as String,
        address: j['address'] as String,
        dateTime: DateTime.parse(j['date_time'] as String),
        status: AppointmentStatus.values.firstWhere(
            (s) => s.name == j['status'],
            orElse: () => AppointmentStatus.pendingPayment),
        queueNumber: j['queue_number'] as int?,
        queueTotal: j['queue_total'] as int?,
      );

  @override
  List<Object?> get props => [id, status, dateTime, queueNumber];

  String? get referenceNumber => null;

  get consultationFee => null;

  get dateText => null;

  get timeText => null;

  Object? get paymentCode => null;

  static Object? fromDraftOrDemo(
      {AppointmentModel? appointment,
      String? appointmentId,
      required String dateText,
      required String timeText}) {}

  copyWith(
      {required id,
      required String paymentMethod,
      required double consultationFee,
      required double price}) {}

  static Object? resolveId(
      {String? explicitId, required AppointmentModel appointment}) {}

  Object? withPaymentPending() {}
}
