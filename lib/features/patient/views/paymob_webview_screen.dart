import 'package:flutter/material.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/paymob_model_demo/paymob_webview_model.dart';
import 'payment_success_screen.dart';
import 'package:tabibak/core/constants/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class PaymobWebviewScreen extends StatelessWidget {
  final String selectedDate;
  final String selectedTime;
  final String? appointmentId;
  final AppointmentModel? appointment;

  const PaymobWebviewScreen({
    Key? key,
    required this.selectedDate,
    required this.selectedTime,
    this.appointmentId,
    this.appointment,
  }) : super(key: key);

  static const Color _primaryTeal = AppColors.primary;
  static const Color _darkTeal = Color(0xFF113F42);
  static const Color _softTealBg = Color(0xFFEAF5F5);
  static const Color _screenBg = Color(0xFFF4F8F8);
  static const Color _mutedText = Color(0xFF7A8B94);
  static const Color _bodyText = Color(0xFF5A6B6B);

  AppointmentModel _currentModel({AppointmentStatus? status}) {
    return PaymobWebviewModel.buildCurrentModel(
      appointment: appointment,
      appointmentId: appointmentId,
      selectedDate: selectedDate,
      selectedTime: selectedTime,
      status: status,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentModel = _currentModel();
    final resolvedAppointmentId = PaymobWebviewModel.resolveAppointmentId(
      explicitId: appointmentId,
      model: currentModel,
    );

    return Directionality(
      textDirection: Directionality.of(context),
      child: Scaffold(
        backgroundColor: _screenBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: _primaryTeal),
          title: Text(
            AppLocalizations.of(context)!.securePaymobPaymentGateway,
            style: TextStyle(
              color: _primaryTeal,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.5),
            child: Container(
              height: 1.5,
              color: _primaryTeal.withValues(alpha: 0.25),
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: _softTealBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: _primaryTeal, width: 2.0),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 44,
                      color: _primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(context)!
                        .completingTheTransactionViaPaymob,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _darkTeal,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.reviewTheBookingDetailsBefore,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedText,
                      fontSize: 13,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _primaryTeal, width: 1.8),
                    ),
                    child: Column(
                      children: [
                        _infoRow(AppLocalizations.of(context)!.doctor,
                            currentModel.doctorName),
                        const SizedBox(height: 8),
                        _infoRow(
                          AppLocalizations.of(context)!.appointment,
                          '${currentModel.dateText} - ${currentModel.timeText}',
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          AppLocalizations.of(context)!.total,
                          AppLocalizations.of(context)!
                              .egp(currentModel.consultationFee.toInt()),
                          isHighlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryTeal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final confirmedModel =
                            await PaymobWebviewModel.confirmDemoPayment(
                          currentModel: currentModel,
                          resolvedAppointmentId: resolvedAppointmentId,
                        );
                        if (!context.mounted) return;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentSuccessScreen(
                              doctorName: confirmedModel.doctorName,
                              appointmentDate: confirmedModel.dateText,
                              appointmentTime: confirmedModel.timeText,
                              referenceNumber:
                                  confirmedModel.referenceNumber ?? '',
                              appointmentId: resolvedAppointmentId,
                              appointment: confirmedModel,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        AppLocalizations.of(context)!.confirmDemoPayment,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.thisIsADemoDesign2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _bodyText,
                      fontSize: 11,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _mutedText,
            fontSize: 13,
            fontFamily: 'Cairo',
          ),
        ),
        Flexible(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isHighlight ? _primaryTeal : _darkTeal,
              fontSize: isHighlight ? 15 : 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ),
      ],
    );
  }
}
