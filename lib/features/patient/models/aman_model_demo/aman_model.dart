import 'package:flutter/services.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/patient/models/appointmemt_model_demo/appointment_model.dart';

class AmanCodeModel {
  AmanCodeModel._();

  static AppointmentModel buildInitialAppointment({
    AppointmentModel? appointment,
    String? appointmentId,
    required double totalAmount,
    required String doctorName,
    required String dateText,
    required String timeText,
    required String referenceNumber,
    required String paymentCode,
  }) {
    final base = AppointmentModel.fromDraftOrDemo(
      appointment: appointment,
      appointmentId: appointmentId,
      dateText: dateText,
      timeText: timeText,
    );

    final resolvedDoctor = (appointment?.doctorName.trim().isNotEmpty == true)
        ? appointment!.doctorName
        : doctorName;

    return base
        .copyWith(
          paymentMethod: 'aman',
          doctorName: resolvedDoctor,
          price: totalAmount,
          consultationFee: totalAmount,
        )
        .withAmanPendingPayment(
          paymentCode: paymentCode,
          referenceNumber: referenceNumber,
          totalAmount: totalAmount,
        );
  }

  static Future<AppointmentModel> persistAmanCode({
    required AppointmentModel currentModel,
    String? explicitAppointmentId,
    required double totalAmount,
    required String referenceNumber,
    required String paymentCode,
  }) async {
    final resolvedId = AppointmentModel.resolveId(
      explicitId: explicitAppointmentId,
      appointment: currentModel,
    );

    final savedModel = currentModel
        .copyWith(
          paymentMethod: 'aman',
          id: resolvedId,
          price: totalAmount,
          consultationFee: totalAmount,
        )
        .withAmanPendingPayment(
          paymentCode: paymentCode,
          referenceNumber: referenceNumber,
          totalAmount: totalAmount,
        );

    try {
      await HiveService.saveBookingDraft(savedModel.toMap());
    } catch (_) {}

    await HiveService.recordPaymentAttempt({
      'appointmentId': resolvedId,
      'method': 'aman',
      'amount': totalAmount,
      'date': savedModel.dateText,
      'time': savedModel.timeText,
      'paymentCode': savedModel.paymentCode ?? paymentCode,
      'referenceNumber': savedModel.referenceNumber ?? referenceNumber,
      'status': 'aman_code_created',
      'appointment': savedModel.toMap(),
    });

    return savedModel;
  }

  static Future<void> copyCodeToClipboard(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
  }
}
