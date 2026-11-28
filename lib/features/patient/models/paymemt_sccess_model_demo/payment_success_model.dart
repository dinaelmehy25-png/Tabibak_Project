import '../../cubit/appointments_cubit_state/appointments_cubit.dart';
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
  }) async {
    final resolvedId = AppointmentModel.resolveId(
      explicitId: explicitAppointmentId,
      appointment: currentModel,
    );
    final updated = await currentModel
        .copyWith(id: resolvedId)
        .persistConfirmedPayment(
          reference: currentModel.referenceNumber ?? fallbackReferenceNumber,
        );
    // تأكيد الحجز + رقم الطابور الحقيقي من الطابور المشترك (المساعد/الدكتور).
    // confirmPaid بتتجاهل لو الحجز اتأكد قبل كده، فمفيش رقم مكرر.
    await AppointmentsCubit().confirmPaid(resolvedId);
    return updated;
  }
}
