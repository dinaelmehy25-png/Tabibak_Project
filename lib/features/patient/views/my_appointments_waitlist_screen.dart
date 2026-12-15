import 'dart:async';

import 'package:tabibak/core/constants/app_colors.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:flutter/material.dart';
import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/slot_hold_model.dart';
import '../models/published_doctors_model.dart';
import '../cubit/appointments_cubit_state/appointments_cubit.dart';
import '../models/myoppintment_model_demo/my_appointments_model.dart';
import 'live_queue_tracking_screen.dart';
import 'patient_navigation.dart';
import 'payment_screen.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

/// «دورك الحالي: رقم 7» → «7»
String? _queueNumberFromText(String? text) {
  if (text == null) return null;
  return RegExp(r'(\d+)').firstMatch(text)?.group(1);
}

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final MyAppointmentsModel _model = MyAppointmentsModel();
  StreamSubscription<dynamic>? _hiveSub;

  @override
  void initState() {
    super.initState();
    _loadFromHive();
    // أي تغيير في المواعيد (تأكيد دفع، مزامنة Firestore) يحدّث القوائم لحظيًا
    _hiveSub = HiveService.box(HiveService.appointments)
        .watch()
        .listen((_) => _loadFromHive());
  }

  @override
  void dispose() {
    _hiveSub?.cancel();
    super.dispose();
  }

  Future<void> _loadFromHive() async {
    await _model.loadFromHive();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _cancelAppointment(Map appointment) async {
    final block = await _model.cancelAppointment(appointment);
    if (!mounted) return;
    if (block != null) {
      // الموديل رفض الإلغاء (فاضل على الموعد أقل من ساعتين): نفس الرسالة
      // بتتعرض هنا، ومفيش أي تغيير في الموعد.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(block, style: const TextStyle(fontFamily: 'Cairo')),
          backgroundColor: const Color(0xFFC02B2B),
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.yourAppointmentWithWasCancelled(
              MyAppointmentsModel.safeStr(appointment['doctorName'], 'الطبيب')),
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _leaveQueue(Map queueItem) async {
    await _model.leaveQueue(queueItem);
    if (!mounted) return;
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.youLeftTheWaitlistOf(
              MyAppointmentsModel.safeStr(queueItem['doctorName'], 'الطبيب')),
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: const Color(0xFFC02B2B),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List tabs = [
      {
        'title': AppLocalizations.of(context)!.upcomingAppointments,
        'badge': _model.upcomingAppointments.isEmpty
            ? null
            : _model.upcomingAppointments.length
      },
      {
        'title': AppLocalizations.of(context)!.activeWaitlist,
        'badge': _model.activeQueues.isEmpty ? null : _model.activeQueues.length
      },
      {
        'title': AppLocalizations.of(context)!.pastCancelledAppointments,
        'badge': _model.cancelledAppointments.isEmpty
            ? null
            : _model.cancelledAppointments.length
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F8),
      // مواعيدي تبويب رئيسي زي الرئيسية والحساب، فشريط التنقل تحت موجود فيه
      bottomNavigationBar: const PatientBottomNav(currentIndex: 1),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildHorizontalTabs(tabs),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                _model.selectedTabIndex == 0
                    ? AppLocalizations.of(context)!.upcomingAppointments2(
                        _model.upcomingAppointments.length)
                    : _model.selectedTabIndex == 1
                        ? AppLocalizations.of(context)!
                            .activeWaitlist2(_model.activeQueues.length)
                        : AppLocalizations.of(context)!
                            .pastCancelledAppointments2(
                                _model.cancelledAppointments.length),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _buildTabContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_model.selectedTabIndex == 0) {
      if (_model.upcomingAppointments.isEmpty) {
        return _buildEmptyState(
          title: AppLocalizations.of(context)!.noUpcomingAppointments,
          subtitle: AppLocalizations.of(context)!.bookYourFirstVisitWith,
        );
      }
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: _model.upcomingAppointments.length,
        itemBuilder: (context, index) {
          final item = _model.upcomingAppointments[index] as Map;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: DetailedAppointmentCard(
              appointmentId: MyAppointmentsModel.safeStr(item['id'], '$index'),
              doctorName: MyAppointmentsModel.safeStr(item['doctorName'], ''),
              specialty: MyAppointmentsModel.safeStr(item['specialty'], ''),
              location: MyAppointmentsModel.safeStr(item['location'], ''),
              doctorIcon:
                  MyAppointmentsModel.safeStr(item['doctorIcon'], '👨‍⚕️'),
              statusText:
                  MyAppointmentsModel.safeStr(item['statusText'], 'مؤكد'),
              statusColor: item['statusColor'] is Color
                  ? item['statusColor'] as Color
                  : const Color(0xFF27AE60),
              dateTimeText: MyAppointmentsModel.dateTimeOf(item),
              hasQueue: item['hasQueue'] == true,
              queueText: MyAppointmentsModel.safeStr(
                  item['queueText'], 'دورك الحالي: رقم 4'),
              totalQueueText:
                  MyAppointmentsModel.safeStr(item['totalQueueText'], 'من 12'),
              progressValue:
                  ((item['progressValue'] as num?) ?? 0.5).toDouble(),
              primaryButtonText: MyAppointmentsModel.safeStr(
                  item['primaryButtonText'], 'تتبع الطابور اللحظي'),
              primaryButtonIcon: item['primaryButtonIcon'] is IconData
                  ? item['primaryButtonIcon'] as IconData
                  : Icons.location_on_outlined,
              consultationFee:
                  ((item['consultationFee'] as num?) ?? 350.0).toDouble(),
              cancelBlockReason: MyAppointmentsModel.cancelBlockReason(item),
              onConfirmCancel: () => _cancelAppointment(item),
            ),
          );
        },
      );
    } else if (_model.selectedTabIndex == 1) {
      if (_model.activeQueues.isEmpty) {
        return _buildEmptyState(
          title: AppLocalizations.of(context)!.noActiveWaitlists,
          subtitle: AppLocalizations.of(context)!.whenADoctorSTimes,
        );
      }
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: _model.activeQueues.length + 1,
        itemBuilder: (context, index) {
          if (index == _model.activeQueues.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.weWillNotifyYouAs,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7A8B94),
                    fontSize: 12,
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                ),
              ),
            );
          }
          final item = _model.activeQueues[index] as Map;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: _buildActiveQueueCard(item),
          );
        },
      );
    } else {
      if (_model.cancelledAppointments.isEmpty) {
        return _buildEmptyState(
          title: AppLocalizations.of(context)!.noPastOrCancelledAppointments,
          subtitle: AppLocalizations.of(context)!.allYourPastAndCancelled,
        );
      }
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: _model.cancelledAppointments.length,
        itemBuilder: (context, index) {
          final item = _model.cancelledAppointments[index] as Map;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: PastAppointmentCard(
              doctorName: MyAppointmentsModel.safeStr(item['doctorName'], ''),
              specialty: MyAppointmentsModel.safeStr(item['specialty'], ''),
              dateTimeText: MyAppointmentsModel.dateTimeOf(item),
              doctorIcon:
                  MyAppointmentsModel.safeStr(item['doctorIcon'], '👨‍⚕️'),
              statusText:
                  MyAppointmentsModel.safeStr(item['statusText'], 'ملغي'),
              statusType:
                  MyAppointmentsModel.safeStr(item['statusType'], 'cancelled'),
            ),
          );
        },
      );
    }
  }

  Widget _buildActiveQueueCard(Map item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: Color.fromARGB((0.3 * 255).round(), 0x1B, 0x7A, 0x7E),
                width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      MyAppointmentsModel.safeStr(item['queueBannerText'],
                          'أنت الآن في قائمة الانتظار الذكية 🔔'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                            MyAppointmentsModel.safeStr(item['doctorName'], ''),
                            style: const TextStyle(
                                color: Color(0xFF113F42),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo')),
                        const SizedBox(height: 2),
                        // التخصص من الموديل زي ما هو: فاضي لو مش معروف
                        // بدل نص ثابت يظهر لكل الدكاترة
                        Text(
                            LocaleCubit.dv(MyAppointmentsModel.safeStr(
                                item['specialty'], '')),
                            style: const TextStyle(
                                color: Color(0xFF7A8B94),
                                fontSize: 13,
                                fontFamily: 'Cairo')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFEAF5F5),
                      border: Border.all(color: AppColors.primary, width: 1.2),
                    ),
                    child: Center(
                        child: Text(
                            MyAppointmentsModel.safeStr(
                                item['doctorIcon'], '👩‍⚕️'),
                            style: const TextStyle(fontSize: 24))),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            LocaleCubit.dv(MyAppointmentsModel.safeStr(
                                item['requestedDate'] ?? item['date'], '—')),
                            style: const TextStyle(
                                color: Color(0xFF113F42),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo')),
                        Text(AppLocalizations.of(context)!.requestedDate,
                            style: TextStyle(
                                color: Color(0xFF7A8B94),
                                fontSize: 12.5,
                                fontFamily: 'Cairo')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                              MyAppointmentsModel.safeStr(item['statusText'],
                                  'في انتظار إتاحة موعد من ملغي...'),
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo')),
                        ),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context)!.status,
                            style: TextStyle(
                                color: Color(0xFF7A8B94),
                                fontSize: 12.5,
                                fontFamily: 'Cairo')),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _bookFromWaitlist(item),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.payment_outlined,
                      color: Colors.white, size: 18),
                  label: Text(AppLocalizations.of(context)!.bookAndPayNow,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo')),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showLeaveQueueBottomSheet(context, item),
                  style: OutlinedButton.styleFrom(
                    side:
                        const BorderSide(color: Color(0xFFC02B2B), width: 1.2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  icon: const Text('❌', style: TextStyle(fontSize: 12)),
                  label: Text(AppLocalizations.of(context)!.leaveTheWaitlist,
                      style: TextStyle(
                          color: Color(0xFFC02B2B),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo')),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// "احجز وادفع الآن" من قايمة الانتظار: بيحجز أول ساعة متاحة في اليوم المطلوب
  /// كموعد "بانتظار الدفع" حقيقي (مع قفل مؤقت)، وبعدين يفتح الدفع بنفس الموعد.
  bool _bookingFromWaitlist = false;

  Future<void> _bookFromWaitlist(Map item) async {
    if (_bookingFromWaitlist) return;
    _bookingFromWaitlist = true;
    try {
      final doctorName = MyAppointmentsModel.safeStr(item['doctorName'], '');
      final date = MyAppointmentsModel.safeStr(
          item['requestedDate'] ?? item['date'], '');
      final times = PublishedDoctorsModel.timesFor('', doctorName);
      final count = date.isEmpty
          ? 0
          : PublishedDoctorsModel.availableCountFor('', doctorName, date);
      String? time;
      for (var i = 0; i < times.length && i < count; i++) {
        final t = times[i].toString();
        // المعاد اللي وقته عدّى النهارده مينفعش يتحجز
        if (PublishedDoctorsModel.isPastSlot(date, t)) continue;
        if (!SlotHoldModel.isSlotTaken(
            doctorName: doctorName, date: date, time: t)) {
          time = t;
          break;
        }
      }
      if (time == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.noTimeIsAvailableRight,
                style: TextStyle(fontFamily: 'Cairo')),
          ),
        );
        return;
      }
      final fee = ((item['consultationFee'] as num?) ?? 350.0).toDouble();
      final id = await AppointmentsCubit().addPendingAppointment(
        doctorName: doctorName,
        specialty: MyAppointmentsModel.safeStr(item['specialty'], ''),
        location: PublishedDoctorsModel.addressOf(
                PublishedDoctorsModel.scheduleOf('', doctorName)?['id']
                        ?.toString() ??
                    '') ??
            MyAppointmentsModel.safeStr(item['location'], ''),
        dateText: date,
        timeText: time,
        consultationFee: fee,
      );
      final profileName = HiveService.getPatientProfile()?.fullName.trim();
      await SlotHoldModel.holdSlot(
        appointmentId: id,
        doctorName: doctorName,
        date: date,
        time: time,
        patientName: (profileName != null && profileName.isNotEmpty)
            ? profileName
            : 'مريض',
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            selectedDate: date,
            selectedTime: time!,
            consultationFee: fee,
            appointmentId: id,
          ),
        ),
      );
    } finally {
      _bookingFromWaitlist = false;
    }
  }

  void _showLeaveQueueBottomSheet(BuildContext context, Map queueItem) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                      color: const Color(0xFFD2E0E0),
                      borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Text(AppLocalizations.of(context)!.leaveTheWaitlist2,
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo')),
              const SizedBox(height: 8),
              Text(AppLocalizations.of(context)!.youWillLoseYourCurrent,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Color(0xFF7A8B94),
                      fontSize: 14,
                      fontFamily: 'Cairo')),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: AppColors.primary, width: 1.2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.back,
                          style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _leaveQueue(queueItem);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC02B2B),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.confirm,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Color(0xFFE8F3F3)),
                child: Center(child: _buildCalendarPlusIcon())),
            const SizedBox(height: 24),
            Text(title,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo')),
            const SizedBox(height: 10),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFF7A8B94),
                    fontSize: 14,
                    fontFamily: 'Cairo',
                    height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarPlusIcon() {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 68,
            height: 60,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary, width: 3.5)),
            child: Column(
              children: [
                Container(
                    height: 16,
                    decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12)))),
                const Expanded(
                    child: Center(
                        child: Icon(Icons.add,
                            color: AppColors.primary, size: 26))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(
              width: 42), // مكان زرار الريفرش اتشال (بيحافظ على توسيط العنوان)
          // Expanded + maxLines: العنوان الطويل يتقصّر بدل ما يزق الزرار بره الشاشة.
          Expanded(
            child: Text(AppLocalizations.of(context)!.myAppointmentsAndWaitlist,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo')),
          ),
          _buildCircleIconButton(
            icon: Icons.arrow_forward_rounded,
            onTap: () {
              // لو الشاشة اتفتحت فوق غيرها (بعد الحجز مثلًا) بنرجع للي وراها.
              // ولو هي أول صفحة (اتفتحت كتبويب بـ Get.off) مفيش حاجة نرجع لها،
              // فبنروح للرئيسية بدل ما الزرار يبقى ميت.
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                PatientNavigation.openTab(context, 0);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCircleIconButton(
      {required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: AppColors.primary, width: 1.2)),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }

  Widget _buildHorizontalTabs(List tabs) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Color.fromARGB((0.3 * 255).round(), 0x1B, 0x7A, 0x7E),
              width: 1.2)),
      child: Directionality(
        textDirection: Directionality.of(context),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(tabs.length, (index) {
              final isSelected = _model.selectedTabIndex == index;
              final tabData = tabs[index] as Map;
              return GestureDetector(
                onTap: () => setState(() => _model.selectedTabIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 2.0),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                      color:
                          isSelected ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tabData['badge'] != null) ...[
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                              color: isSelected
                                  ? Color.fromARGB(
                                      (0.2 * 255).round(), 0xFF, 0xFF, 0xFF)
                                  : AppColors.primary,
                              shape: BoxShape.circle),
                          child: Text(
                            '${tabData['badge']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        tabData['title'] as String,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF7A8B94),
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class PastAppointmentCard extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String dateTimeText;
  final String doctorIcon;
  final String statusText;
  final String statusType;

  const PastAppointmentCard({
    Key? key,
    required this.doctorName,
    required this.specialty,
    required this.dateTimeText,
    required this.doctorIcon,
    required this.statusText,
    required this.statusType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = statusType == 'completed';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: Color.fromARGB((0.3 * 255).round(), 0x1B, 0x7A, 0x7E),
            width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFFEAF5F5) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isCompleted
                      ? Color.fromARGB((0.3 * 255).round(), 0x1B, 0x7A, 0x7E)
                      : const Color(0xFFC02B2B),
                  width: 1.2),
            ),
            child: Text(statusText,
                style: TextStyle(
                    color: isCompleted
                        ? AppColors.primary
                        : const Color(0xFFC02B2B),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo')),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(doctorName,
                          style: const TextStyle(
                              color: Color(0xFF113F42),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo')),
                      const SizedBox(height: 2),
                      Text(LocaleCubit.dv(specialty),
                          style: const TextStyle(
                              color: Color(0xFF7A8B94),
                              fontSize: 13,
                              fontFamily: 'Cairo')),
                      const SizedBox(height: 4),
                      Text(LocaleCubit.dv(dateTimeText),
                          style: const TextStyle(
                              color: Color(0xFF7A8B94),
                              fontSize: 12,
                              fontFamily: 'Cairo')),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFEAF5F5),
                      border: Border.all(color: AppColors.primary, width: 1.2)),
                  child: Center(
                      child: Text(doctorIcon,
                          style: const TextStyle(fontSize: 24))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DetailedAppointmentCard extends StatefulWidget {
  final String appointmentId;
  final String doctorName;
  final String specialty;
  final String location;
  final String doctorIcon;
  final String statusText;
  final Color statusColor;
  final String dateTimeText;
  final bool hasQueue;
  final String? queueText;
  final String? totalQueueText;
  final double? progressValue;
  final String primaryButtonText;
  final IconData primaryButtonIcon;
  final double consultationFee;
  final String? cancelBlockReason;
  final VoidCallback? onConfirmCancel;

  const DetailedAppointmentCard({
    Key? key,
    required this.appointmentId,
    required this.doctorName,
    required this.specialty,
    required this.location,
    required this.doctorIcon,
    required this.statusText,
    required this.statusColor,
    required this.dateTimeText,
    required this.hasQueue,
    this.queueText,
    this.totalQueueText,
    this.progressValue,
    required this.primaryButtonText,
    required this.primaryButtonIcon,
    required this.consultationFee,
    this.cancelBlockReason,
    this.onConfirmCancel,
  }) : super(key: key);

  @override
  State<DetailedAppointmentCard> createState() =>
      _DetailedAppointmentCardState();
}

class _DetailedAppointmentCardState extends State<DetailedAppointmentCard> {
  void _showCancelBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                      color: const Color(0xFFD2E0E0),
                      borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              Text(AppLocalizations.of(context)!.cancelAppointment,
                  style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo')),
              const SizedBox(height: 8),
              Text(
                  AppLocalizations.of(context)!
                      .doYouWantToCancel(widget.doctorName),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFF7A8B94),
                      fontSize: 14,
                      fontFamily: 'Cairo')),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  // داخل الساعتين: الزرار مقفول والسبب مكتوب تحت.
                  onPressed: widget.cancelBlockReason != null
                      ? null
                      : () {
                          Navigator.pop(context);
                          if (widget.onConfirmCancel != null) {
                            widget.onConfirmCancel!();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC02B2B),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Text(AppLocalizations.of(context)!.cancelAppointment,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo')),
                ),
              ),
              if (widget.cancelBlockReason != null) ...[
                const SizedBox(height: 12),
                Text(widget.cancelBlockReason!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFFC02B2B),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo')),
              ],
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: Color.fromARGB((0.3 * 255).round(), 0x1B, 0x7A, 0x7E),
              width: 1.2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Color.fromARGB(
                            (0.3 * 255).round(), 0x1B, 0x7A, 0x7E))),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(LocaleCubit.dv(widget.statusText),
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo')),
                    const SizedBox(width: 6),
                    Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: widget.statusColor)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(widget.doctorName,
                        style: const TextStyle(
                            color: Color(0xFF113F42),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo')),
                    const SizedBox(height: 2),
                    Text(LocaleCubit.dv(widget.specialty),
                        style: const TextStyle(
                            color: Color(0xFF7A8B94),
                            fontSize: 13,
                            fontFamily: 'Cairo')),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                            child: Text(widget.location,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    color: Color(0xFF5A6B6B),
                                    fontSize: 12,
                                    fontFamily: 'Cairo'))),
                        const SizedBox(width: 4),
                        const Text('📍', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEAF5F5),
                    border: Border.all(color: AppColors.primary, width: 1.2)),
                child: Center(
                    child: Text(widget.doctorIcon,
                        style: const TextStyle(fontSize: 24))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: const Color(0xFFEAF5F5),
                borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(LocaleCubit.dv(widget.dateTimeText),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo')),
                const SizedBox(width: 8),
                const Text('📅', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
          if (widget.hasQueue) ...[
            const SizedBox(height: 12),
            Directionality(
              textDirection: Directionality.of(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Flexible: نص الطابور الطويل بيتقصّر بنقط بدل ما يخرج
                  // بره الكارت.
                  Flexible(
                    child: Text(widget.queueText ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Color(0xFF113F42),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo')),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.totalQueueText ?? '',
                      style: const TextStyle(
                          color: Color(0xFF7A8B94),
                          fontSize: 12,
                          fontFamily: 'Cairo')),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: Directionality.of(context),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (widget.progressValue ?? 0.5).clamp(0.0, 1.0),
                  backgroundColor: const Color(0xFFE2EEEE),
                  color: AppColors.primary,
                  minHeight: 6,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFE2EEEE), thickness: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showCancelBottomSheet(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: Color.fromARGB(
                              (0.4 * 255).round(), 0x1B, 0x7A, 0x7E)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🗑️', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 6),
                        Text(AppLocalizations.of(context)!.cancelAppointment,
                            style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo')),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                // الحالة بس: من غير زرار دفع. زرار التتبع بيظهر لما الموعد
                // يتأكد ويبقى له رقم في الطابور (hasQueue).
                child: !widget.hasQueue
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(LocaleCubit.dv(widget.statusText),
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo')),
                        ),
                      )
                    : InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LiveQueueTrackingScreen(
                                appointment: AppointmentModel(
                                  id: widget.appointmentId,
                                  doctorName: widget.doctorName,
                                  specialty: widget.specialty,
                                  location: widget.location,
                                  doctorIcon: widget.doctorIcon,
                                  dateLabel: widget.dateTimeText,
                                  timeLabel: '',
                                  visitType: 'كشف',
                                  price: widget.consultationFee,
                                  status: AppointmentStatus.upcoming,
                                  queueNumber:
                                      _queueNumberFromText(widget.queueText),
                                ),
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(widget.primaryButtonIcon,
                                  size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(widget.primaryButtonText,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo')),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
