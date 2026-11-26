import '../appointmemt_model_demo/appointment_model.dart';

class PaymentSuccessModel {
  PaymentSuccessModel._();

  static AppointmentModel buildInitialAppointment({
    AppointmentModel? appointment,
    String? appointmentId,
    required String doctorName,
    required String dateText,
    required String timeText,
    required String referenceNumber,
  }) {
    final model = AppointmentModel.fromDraftOrDemo(
      appointment: appointment,
      appointmentId: appointmentId,
      dateText: dateText,
      timeText: timeText,
    );
    return model.copyWith(
      doctorName: doctorName.trim().isNotEmpty ? doctorName : model.doctorName,
      referenceNumber: (model.referenceNumber != null &&
              model.referenceNumber!.trim().isNotEmpty)
          ? model.referenceNumber
          : referenceNumber,
    );
  }

  static Future<AppointmentModel> persistPaymentSuccess({
    required AppointmentModel currentModel,
    String? explicitAppointmentId,
    String? fallbackReferenceNumber,
  }) {
    final resolvedId = AppointmentModel.resolveId(
      explicitId: explicitAppointmentId,
      appointment: currentModel,
    );
    return currentModel.copyWith(id: resolvedId).persistConfirmedPayment(
          reference: currentModel.referenceNumber ?? fallbackReferenceNumber,
        );
  }
}
