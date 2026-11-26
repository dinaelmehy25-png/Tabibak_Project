import 'package:tabibak/core/storage/hive_service.dart';
import '../appointmemt_model_demo/appointment_model.dart';
import 'paymob_webview_demo.dart';

class PaymobWebviewModel {
  PaymobWebviewModel._();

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
    final resolvedRef = (model.referenceNumber != null &&
            model.referenceNumber!.trim().isNotEmpty)
        ? model.referenceNumber!.trim()
        : PaymobWebviewDemo.defaultReferenceNumber;

    var updated = model.copyWith(referenceNumber: resolvedRef);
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

  static Future<AppointmentModel> confirmDemoPayment({
    required AppointmentModel currentModel,
    required String resolvedAppointmentId,
  }) async {
    final reference = (currentModel.referenceNumber != null &&
            currentModel.referenceNumber!.trim().isNotEmpty)
        ? currentModel.referenceNumber!.trim()
        : PaymobWebviewDemo.defaultReferenceNumber;

    final confirmedModel = currentModel.withConfirmedPayment(
      reference: reference,
    );

    try {
      await HiveService.saveBookingDraft(confirmedModel.toMap());
    } catch (_) {}

    await HiveService.recordPaymentAttempt({
      'appointmentId': resolvedAppointmentId,
      'method': HiveService.getLastPaymentMethod(),
      'amount': confirmedModel.consultationFee,
      'date': confirmedModel.dateText,
      'time': confirmedModel.timeText,
      'referenceNumber': confirmedModel.referenceNumber,
      'status': 'webview_confirmed',
      'appointment': confirmedModel.toMap(),
    });

    return confirmedModel;
  }
}
