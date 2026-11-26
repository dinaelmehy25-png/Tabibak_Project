import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

import '../models/booking_ result_model_demo/booking_result_demo.dart';
import '../models/booking_ result_model_demo/booking_result_model.dart';
import 'my_appointments_waitlist_screen.dart';

class BookingResultScreen extends StatefulWidget {
  final String doctorName;
  final String appointmentDate;
  final String appointmentTime;
  final String statusText;
  final String referenceNumber;
  final bool isWaitlist;

  const BookingResultScreen({
    Key? key,
    this.doctorName = BookingResultDemo.defaultDoctorName,
    this.appointmentDate = BookingResultDemo.defaultAppointmentDate,
    this.appointmentTime = BookingResultDemo.defaultAppointmentTime,
    this.statusText = BookingResultDemo.defaultStatusText,
    this.referenceNumber = BookingResultDemo.defaultReferenceNumber,
    this.isWaitlist = BookingResultDemo.defaultIsWaitlist,
  }) : super(key: key);

  @override
  State<BookingResultScreen> createState() => _BookingResultScreenState();
}

class _BookingResultScreenState extends State<BookingResultScreen> {
  @override
  void initState() {
    super.initState();
    _saveBookingResult();
  }

  Future<void> _saveBookingResult() async {
    final model = BookingResultModel(
      doctorName: widget.doctorName,
      appointmentDate: widget.appointmentDate,
      appointmentTime: widget.appointmentTime,
      statusText: widget.statusText,
      referenceNumber: widget.referenceNumber,
      isWaitlist: widget.isWaitlist,
    );
    await model.persistResult();
  }

  @override
  Widget build(BuildContext context) {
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
                child: Icon(
                  widget.isWaitlist
                      ? Icons.hourglass_top_rounded
                      : Icons.check_rounded,
                  color: Colors.white,
                  size: 60,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                widget.statusText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.doctorName} — ${widget.appointmentDate} (${widget.appointmentTime})',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF5A6B6B),
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.referenceNumber,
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
