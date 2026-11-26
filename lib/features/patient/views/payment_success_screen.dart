import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:tabibak/features/patient/models/paymemt_sccess_model_demo/payment_success_demo.dart';
import 'package:tabibak/features/patient/views/my_appointments_waitlist_screen.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/paymemt_sccess_model_demo/payment_success_model.dart';

class PaymentSuccessScreen extends StatefulWidget {
  final String doctorName;
  final String appointmentDate;
  final String appointmentTime;
  final String referenceNumber;
  final String? appointmentId;
  final AppointmentModel? appointment;

  const PaymentSuccessScreen({
    Key? key,
    this.doctorName = PaymentSuccessDemo.defaultDoctorName,
    this.appointmentDate = PaymentSuccessDemo.defaultAppointmentDate,
    this.appointmentTime = PaymentSuccessDemo.defaultAppointmentTime,
    this.referenceNumber = PaymentSuccessDemo.defaultReferenceNumber,
    this.appointmentId,
    this.appointment,
  }) : super(key: key);

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  late AppointmentModel _appointmentModel;

  @override
  void initState() {
    super.initState();
    _appointmentModel = PaymentSuccessModel.buildInitialAppointment(
      appointment: widget.appointment,
      appointmentId: widget.appointmentId,
      doctorName: widget.doctorName,
      dateText: widget.appointmentDate,
      timeText: widget.appointmentTime,
      referenceNumber: widget.referenceNumber,
    );
    _persistPaymentSuccess();
  }

  Future<void> _persistPaymentSuccess() async {
    final confirmedModel = await PaymentSuccessModel.persistPaymentSuccess(
      currentModel: _appointmentModel,
      explicitAppointmentId: widget.appointmentId,
      fallbackReferenceNumber: widget.referenceNumber,
    );

    if (mounted) {
      setState(() {
        _appointmentModel = confirmedModel;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayReference =
        _appointmentModel.referenceNumber ?? widget.referenceNumber;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 64,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'تم الدفع بنجاح',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'تم تأكيد حجزك مع ${_appointmentModel.doctorName} يوم ${_appointmentModel.dateText} - ${_appointmentModel.timeText}.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF5A6B6B),
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                displayReference,
                style: const TextStyle(
                  color: Color(0xFF7A8B94),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Cairo',
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 220,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyAppointmentsScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'عرض مواعيدي',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
