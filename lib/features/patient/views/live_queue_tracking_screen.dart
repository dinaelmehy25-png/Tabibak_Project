import 'package:tabibak/core/constants/app_colors.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/liveQueue_model_demo/live_queue_model.dart';

class LiveQueueTrackingScreen extends StatefulWidget {
  final AppointmentModel? appointment;

  const LiveQueueTrackingScreen({
    Key? key,
    this.appointment,
  }) : super(key: key);

  @override
  State<LiveQueueTrackingScreen> createState() =>
      _LiveQueueTrackingScreenState();
}

class _LiveQueueTrackingScreenState extends State<LiveQueueTrackingScreen> {
  late LiveQueueModel _queueModel;
  final Set<String> _selectedTickets = {};
  String? _alertBannerText;
  Timer? _alertBannerTimer;

  @override
  void initState() {
    super.initState();
    _queueModel = LiveQueueModel.initial(appointment: widget.appointment);
    _selectedTickets.add('${_queueModel.myTicketNumber}');
  }

  @override
  void dispose() {
    _alertBannerTimer?.cancel();
    super.dispose();
  }

  void _showAlertStatusBanner(bool enabled) {
    _alertBannerTimer?.cancel();
    setState(() {
      _alertBannerText = enabled ? 'تم تفعيل التنبيه' : 'تم إيقاف التنبيه';
    });
    _alertBannerTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _alertBannerText = null;
      });
    });
  }

  void _toggleTicketSelection(String ticketNumber) {
    setState(() {
      if (_selectedTickets.contains(ticketNumber)) {
        _selectedTickets.remove(ticketNumber);
      } else {
        _selectedTickets.add(ticketNumber);
      }
    });
  }

  void _advanceQueueDemo() {
    setState(() {
      _queueModel.advanceServingDemo();
    });
  }

  void _showDelayConfirmationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD2E0E0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'إبلاغ المساعد بالتأخر؟',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'سنخبر مساعد العيادة أنك ستتأخر 10 دقائق، وقد يتم تقديم دور مريض آخر مؤقتاً.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7A8B94),
                    fontSize: 13.5,
                    fontFamily: 'Cairo',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'رجوع',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await _queueModel.confirmDelay10Min();
                          if (!mounted) return;
                          setState(() {});
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'تم إبلاغ مساعد العيادة بتأخرك بنجاح',
                                style: TextStyle(fontFamily: 'Cairo'),
                              ),
                              backgroundColor: AppColors.primary,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'تأكيد التأخر',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQueueItem({
    required String ticketNumber,
    required String title,
    required String statusLabel,
    required Color statusColor,
    required Color statusBgColor,
    required bool isCurrent,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const accentColor = AppColors.primary;
    final bool isHighlighted = isSelected || isCurrent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isCurrent ? const Color(0xFFF0F9F9) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted
                ? accentColor
                : accentColor.withValues(alpha: 0.7),
            width: isHighlighted ? 2.2 : 1.5,
          ),
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? accentColor : const Color(0xFFEAF5F5),
                border: Border.all(
                  color: accentColor.withValues(alpha: isCurrent ? 1.0 : 0.45),
                  width: 1.3,
                ),
              ),
              child: Center(
                child: Text(
                  ticketNumber,
                  style: TextStyle(
                    color: isCurrent ? Colors.white : const Color(0xFF113F42),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF113F42),
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusBgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isCurrent
                      ? accentColor
                      : statusColor.withValues(alpha: 0.45),
                  width: 1.1,
                ),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final queueRows = _queueModel.buildQueueRows();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8F8),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          centerTitle: true,
          automaticallyImplyLeading: false,
          titleSpacing: 12,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
              const Text(
                'تتبع الطابور اللحظي',
                style: TextStyle(
                  color: Color(0xFF0F6B6E),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              InkWell(
                onTap: _advanceQueueDemo,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'تحديث مباشر',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      CircleAvatar(
                          radius: 3.5, backgroundColor: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 1.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFEAF5F5),
                          border:
                              Border.all(color: AppColors.primary, width: 1.6),
                        ),
                        child: Center(
                          child: Text(_queueModel.doctorIcon,
                              style: const TextStyle(fontSize: 25)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _queueModel.doctorName,
                              style: const TextStyle(
                                color: Color(0xFF113F42),
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _queueModel.specialty,
                              style: const TextStyle(
                                color: Color(0xFF7A8B94),
                                fontSize: 12.5,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text('📍',
                                    style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _queueModel.location,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF5A6B6B),
                                      fontSize: 11.5,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.8),
                      width: 1.7,
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 190,
                        height: 190,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 190,
                              height: 190,
                              child: CircularProgressIndicator(
                                value: _queueModel.queueProgress,
                                strokeWidth: 14,
                                backgroundColor: const Color(0xFFEAF5F5),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_alertBannerText != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _queueModel.isAlertEnabled
                                          ? AppColors.primary
                                          : const Color(0xFF5A7D7F),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _alertBannerText!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ),
                                ],
                                const Text(
                                  'رقم دورك',
                                  style: TextStyle(
                                    color: Color(0xFF7A8B94),
                                    fontSize: 12.5,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                Text(
                                  '${_queueModel.myTicketNumber}',
                                  style: const TextStyle(
                                    color: Color(0xFF113F42),
                                    fontSize: 48,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Cairo',
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'الدور الحالي بالداخل: ${_queueModel.currentServingNumber}',
                                  style: const TextStyle(
                                    color: Color(0xFF113F42),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF5F5),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.45),
                                      width: 1.1,
                                    ),
                                  ),
                                  child: Text(
                                    _queueModel.remainingBadgeText,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.85),
                            width: 1.7,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Text('🏥', style: TextStyle(fontSize: 13)),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'حالة العيادة',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFF7A8B94),
                                      fontSize: 11.5,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: const [
                                CircleAvatar(
                                    radius: 3.5,
                                    backgroundColor: Color(0xFF27AE60)),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'العيادة تعمل بانتظام',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFF113F42),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.85),
                            width: 1.7,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Text('⏱️', style: TextStyle(fontSize: 13)),
                                SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'الوقت المتوقع للدخول',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFF7A8B94),
                                      fontSize: 11.5,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _queueModel.estimatedMinutesText,
                              style: const TextStyle(
                                color: Color(0xFF113F42),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                            Text(
                              _queueModel.estimatedTimeLabel,
                              style: const TextStyle(
                                color: Color(0xFF7A8B94),
                                fontSize: 10.5,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'ترتيب الحالات بصالة الانتظار',
                  style: TextStyle(
                    color: Color(0xFF113F42),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(queueRows.length, (index) {
                  final row = queueRows[index] as Map;
                  final ticketNum = row['ticketNumber'] as String;
                  return Padding(
                    padding: EdgeInsets.only(
                        bottom: index == queueRows.length - 1 ? 0 : 10),
                    child: _buildQueueItem(
                      ticketNumber: ticketNum,
                      title: row['title'] as String,
                      statusLabel: row['statusLabel'] as String,
                      statusColor: row['statusColor'] as Color,
                      statusBgColor: row['statusBgColor'] as Color,
                      isCurrent: row['isCurrent'] as bool,
                      isSelected: _selectedTickets.contains(ticketNum),
                      onTap: () => _toggleTicketSelection(ticketNum),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.75),
                      width: 1.6,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                '🔔 تنبيهي عند اقتراب دوري',
                                style: TextStyle(
                                  color: Color(0xFF113F42),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                              Text(
                                'إشعار عندما يتبقى مريض واحد',
                                style: TextStyle(
                                  color: Color(0xFF7A8B94),
                                  fontSize: 11.5,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: _queueModel.isAlertEnabled,
                            activeTrackColor: AppColors.primary,
                            onChanged: (value) async {
                              await _queueModel.updateAlertEnabled(value);
                              if (!mounted) return;
                              setState(() {});
                              _showAlertStatusBanner(value);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFF7FBFB),
                            side: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () =>
                              _showDelayConfirmationBottomSheet(context),
                          child: const Text(
                            '⚠️ الاعتذار / التأخر 10 دقائق',
                            style: TextStyle(
                              color: Color(0xFF113F42),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                      color: AppColors.primary, width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {},
                                child: const Text(
                                  '🧭 الاتجاهات',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () {},
                                child: const Text(
                                  '📞 اتصل بالمساعد',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: _advanceQueueDemo,
                    child: const Text(
                      '▶ تجربة: تقدّم الطابور بمريض واحد (للعرض فقط)',
                      style: TextStyle(
                        color: Color(0xFF5A6B6B),
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
