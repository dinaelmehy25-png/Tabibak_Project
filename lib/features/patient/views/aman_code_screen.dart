import 'package:flutter/material.dart';
import 'package:tabibak/features/patient/models/aman_model_demo/aman_model.dart';
import '../models/aman_model_demo/aman_code_demo.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';

class AmanCodeScreen extends StatefulWidget {
  final double totalAmount;
  final String doctorName;
  final String appointmentDate;
  final String appointmentTime;
  final String referenceNumber;
  final String paymentCode;
  final String? appointmentId;
  final AppointmentModel? appointment;

  const AmanCodeScreen({
    Key? key,
    required this.totalAmount,
    this.doctorName = AmanCodeDemo.defaultDoctorName,
    this.appointmentDate = AmanCodeDemo.defaultAppointmentDate,
    this.appointmentTime = AmanCodeDemo.defaultAppointmentTime,
    this.referenceNumber = AmanCodeDemo.defaultReferenceNumber,
    this.paymentCode = AmanCodeDemo.defaultPaymentCode,
    this.appointmentId,
    this.appointment,
  }) : super(key: key);

  @override
  State<AmanCodeScreen> createState() => _AmanCodeScreenState();
}

class _AmanCodeScreenState extends State<AmanCodeScreen> {
  late AppointmentModel _appointmentModel;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _appointmentModel = AmanCodeModel.buildInitialAppointment(
      appointment: widget.appointment,
      appointmentId: widget.appointmentId,
      totalAmount: widget.totalAmount,
      doctorName: widget.doctorName,
      dateText: widget.appointmentDate,
      timeText: widget.appointmentTime,
      referenceNumber: widget.referenceNumber,
      paymentCode: widget.paymentCode,
    );
    _persistAmanCode();
  }

  Future<void> _persistAmanCode() async {
    final savedModel = await AmanCodeModel.persistAmanCode(
      currentModel: _appointmentModel,
      explicitAppointmentId: widget.appointmentId,
      totalAmount: widget.totalAmount,
      referenceNumber: widget.referenceNumber,
      paymentCode: widget.paymentCode,
    );

    if (mounted) {
      setState(() {
        _appointmentModel = savedModel;
      });
    }
  }

  Future<void> _copyPaymentCode(String code) async {
    await AmanCodeModel.copyCodeToClipboard(code);
    if (!mounted) return;
    setState(() {
      _copied = true;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم نسخ كود الدفع بنجاح',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: AmanCodeDemo.primaryTeal,
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayPaymentCode =
        _appointmentModel.paymentCode ?? widget.paymentCode;
    final displayReference =
        _appointmentModel.referenceNumber ?? widget.referenceNumber;
    final displayAmount = _appointmentModel.consultationFee.toInt();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AmanCodeDemo.screenBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AmanCodeDemo.primaryTeal,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AmanCodeDemo.softTealBg, width: 4),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'تم إنشاء كود الدفع',
                  style: TextStyle(
                    color: AmanCodeDemo.primaryTeal,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AmanCodeDemo.softTealBg,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AmanCodeDemo.primaryTeal, width: 1.5),
                  ),
                  child: Text(
                    _appointmentModel.statusLabel,
                    style: const TextStyle(
                      color: AmanCodeDemo.darkTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'اذهب لأقرب فرع أمان أو باي باي وادفع $displayAmount ج.م لتأكيد حجزك مع ${_appointmentModel.doctorName} يوم ${_appointmentModel.dateText} - ${_appointmentModel.timeText} باستخدام الكود أدناه.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AmanCodeDemo.bodyText,
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: AmanCodeDemo.primaryTeal, width: 1.8),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'كود الدفع',
                        style: TextStyle(
                          color: AmanCodeDemo.mutedText,
                          fontSize: 13,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        displayPaymentCode,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AmanCodeDemo.primaryTeal,
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _copyPaymentCode(displayPaymentCode),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AmanCodeDemo.softTealBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AmanCodeDemo.primaryTeal, width: 1.5),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _copied
                                    ? Icons.check_circle_rounded
                                    : Icons.copy_rounded,
                                size: 16,
                                color: AmanCodeDemo.primaryTeal,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _copied ? 'تم النسخ' : 'نسخ الكود',
                                style: const TextStyle(
                                  color: AmanCodeDemo.darkTeal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AmanCodeDemo.primaryTeal, width: 1.2),
                  ),
                  child: Text(
                    'الرقم المرجعي: $displayReference',
                    style: const TextStyle(
                      color: AmanCodeDemo.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 220,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AmanCodeDemo.primaryTeal,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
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
      ),
    );
  }
}
