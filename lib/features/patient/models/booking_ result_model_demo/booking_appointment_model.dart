import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/core/storage/hive_service.dart';

import '../../cubit/bookin_cuibt_state/booking_cubit.dart';
import '../../cubit/bookin_cuibt_state/booking_state.dart';
import '../appointmemt_model_demo/appointment_model.dart';

class BookingAppointmentModel {
  static const String defaultDoctorName = 'د. أحمد حسام';
  static const String defaultSpecialty = 'استشاري أمراض القلب والأوعية الدموية';
  static const String defaultLocation = 'مدينة نصر، القاهرة';
  static const String defaultTimeLabel = '05:00 م';
  static const String fallbackDateLabel = 'الخميس 22 أكتوبر';

  static AppointmentModel buildDraftModel(
    BookingLoaded state, {
    String id = '',
    String doctorName = defaultDoctorName,
    String specialty = defaultSpecialty,
    String location = defaultLocation,
  }) {
    final timeStr = state.selectedTime ?? defaultTimeLabel;
    return AppointmentModel.legacy(
      id: id,
      doctorName: doctorName,
      specialty: specialty,
      location: location,
      dateText: state.selectedDate,
      timeText: timeStr,
      consultationType: state.consultationType,
      consultationFee: state.totalAmount,
      status: 'pending',
    );
  }

  static Future<void> saveDraftFromState(
    BookingLoaded state, {
    String id = '',
  }) async {
    final model = buildDraftModel(state, id: id);
    await HiveService.saveBookingDraft(model.toMap());
  }

  static Future<String> persistBookingDraftAndAppointment(
    BookingLoaded state,
  ) async {
    final draftModel = buildDraftModel(state);
    final String appointmentId =
        await HiveService.addUpcomingAppointmentFromBooking(
      doctorName: draftModel.doctorName,
      specialty: draftModel.specialty,
      location: draftModel.location,
      dateText: draftModel.dateText,
      timeText: draftModel.timeText,
      consultationFee: draftModel.consultationFee,
    );

    final persistedModel = draftModel.copyWith(id: appointmentId);
    await HiveService.saveBookingDraft(persistedModel.toMap());

    return appointmentId;
  }

  static Future<void> joinSmartWaitlist(BookingLoaded state) async {
    await HiveService.addToSmartWaitlist({
      'doctorName': defaultDoctorName,
      'date': state.selectedDate,
      'consultationType': state.consultationType,
      'joinedAt': DateTime.now().toIso8601String(),
    });
    await HiveService.addActiveQueueFromWaitlist(
      doctorName: defaultDoctorName,
      specialty: defaultSpecialty,
      requestedDate: state.selectedDate,
      consultationFee: state.totalAmount,
    );
  }

  static void onDateSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String fullDateString,
  ) {
    cubit.selectDate(fullDateString);
    final updatedState = BookingLoaded(
      selectedDate: fullDateString,
      selectedTime: state.selectedTime,
      consultationType: state.consultationType,
      totalAmount: state.totalAmount,
    );
    saveDraftFromState(updatedState);
  }

  static void onTimeSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String timeStr,
  ) {
    cubit.selectTime(timeStr);
    final updatedState = BookingLoaded(
      selectedDate: state.selectedDate,
      selectedTime: timeStr,
      consultationType: state.consultationType,
      totalAmount: state.totalAmount,
    );
    saveDraftFromState(updatedState);
  }

  static void onConsultationTypeSelected(
    BookingCubit cubit,
    BookingLoaded state,
    String typeKey,
    double fee,
  ) {
    cubit.selectConsultationType(typeKey, fee);
    final updatedState = BookingLoaded(
      selectedDate: state.selectedDate,
      selectedTime: state.selectedTime,
      consultationType: typeKey,
      totalAmount: fee,
    );
    saveDraftFromState(updatedState);
  }
}
