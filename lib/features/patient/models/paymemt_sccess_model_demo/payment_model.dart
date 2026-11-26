import 'package:tabibak/core/storage/hive_service.dart';
import '../appointmemt_model_demo/appointment_model.dart';

class PaymentModel {
  PaymentModel._();

  static AppointmentModel buildCurrentModel({
    AppointmentModel? appointment,
    String? appointmentId,
    required String selectedDate,
    required String selectedTime,
    double? totalAmount,
    AppointmentStatus? status,
  }) {
    final model = AppointmentModel.fromDraftOrDemo(
      appointment: appointment,
      appointmentId: appointmentId,
      dateText: selectedDate,
      timeText: selectedTime,
    );

    var updated = model;
    if (totalAmount != null) {
      updated = updated.copyWith(
        price: totalAmount,
        consultationFee: totalAmount,
      );
    }

    return status != null ? updated.copyWith(status: status) : updated;
  }

  static String resolveAppointmentId({
    String? explicitId,
    required AppointmentModel model,
  }) {
    return AppointmentModel.resolveId(
      explicitId: explicitId,
      appointment: model,
    );
  }

  static Future<void> persistSelectedMethod({
    required String method,
    required AppointmentModel currentModel,
  }) async {
    try {
      await HiveService.saveBookingDraft(
        currentModel.copyWith(paymentMethod: method).toMap(),
      );
    } catch (_) {}
  }

  static Future<void> recordAmanAttempt({
    required String method,
    required double totalAmount,
    required AppointmentModel pendingModel,
    required String resolvedAppointmentId,
  }) async {
    try {
      await HiveService.saveBookingDraft(pendingModel.toMap());
    } catch (_) {}

    await HiveService.recordPaymentAttempt({
      'appointmentId': resolvedAppointmentId,
      'method': method,
      'amount': totalAmount,
      'date': pendingModel.dateText,
      'time': pendingModel.timeText,
      'referenceNumber': pendingModel.referenceNumber,
      'status': 'aman_pending',
      'appointment': pendingModel.toMap(),
    });
  }

  static Future<void> recordGatewayAttempt({
    required String method,
    required double totalAmount,
    required AppointmentModel pendingModel,
    required String resolvedAppointmentId,
  }) async {
    try {
      await HiveService.saveBookingDraft(pendingModel.toMap());
    } catch (_) {}

    await HiveService.recordPaymentAttempt({
      'appointmentId': resolvedAppointmentId,
      'method': method,
      'amount': totalAmount,
      'date': pendingModel.dateText,
      'time': pendingModel.timeText,
      'referenceNumber': pendingModel.referenceNumber,
      'status': 'gateway_pending',
      'appointment': pendingModel.toMap(),
    });
  }
}
