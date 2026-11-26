import 'package:flutter/material.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/paymob_model_demo/paymob_webview_demo.dart';
import '../models/paymob_model_demo/paymob_webview_model.dart';
import 'payment_success_screen.dart';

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

  static const Color _primaryTeal = PaymobWebviewDemo.primaryTeal;
  static const Color _darkTeal = PaymobWebviewDemo.darkTeal;
  static const Color _softTealBg = PaymobWebviewDemo.softTealBg;
  static const Color _screenBg = PaymobWebviewDemo.screenBg;
  static const Color _mutedText = PaymobWebviewDemo.mutedText;
  static const Color _bodyText = PaymobWebviewDemo.bodyText;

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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _screenBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: _primaryTeal),
          title: const Text(
            'بوابة دفع Paymob الآمنة',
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
                  const Text(
                    'جارِ إتمام المعاملة عبر Paymob...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _darkTeal,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'راجع بيانات الحجز قبل تأكيد الدفع التجريبي',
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
                        _infoRow('الطبيب', currentModel.doctorName),
                        const SizedBox(height: 8),
                        _infoRow(
                          'الموعد',
                          '${currentModel.dateText} - ${currentModel.timeText}',
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          'الإجمالي',
                          '${currentModel.consultationFee.toInt()} ج.م',
                          isHighlight: true,
                        ),
                        const SizedBox(height: 8),
                        _infoRow(
                          'الرقم المرجعي',
                          currentModel.referenceNumber ??
                              PaymobWebviewDemo.defaultReferenceNumber,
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
                      child: const Text(
                        'تأكيد الدفع التجريبي',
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
                  const Text(
                    'هذا نموذج تصميمي تجريبي — لن يتم خصم أموال حقيقية.',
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
