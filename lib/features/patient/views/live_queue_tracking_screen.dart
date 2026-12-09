import 'package:tabibak/core/constants/app_colors.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tabibak/core/storage/hive_service.dart';

import '../models/appointmemt_model_demo/appointment_model.dart';
import '../models/liveQueue_model_demo/live_queue_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/localization/locale_cubit.dart';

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
  StreamSubscription<dynamic>? _queueSub;

  @override
  void initState() {
    super.initState();
    _queueModel = LiveQueueModel.initial(appointment: widget.appointment);
    _selectedTickets.add('${_queueModel.myTicketNumber}');
    // الطابور بيتزامن مع Firestore، فأي حركة من المساعد تظهر هنا لحظيًا
    _queueSub = HiveService.box(HiveService.queue).watch().listen((_) {
      if (!mounted) return;
      setState(() => _queueModel.refreshFromQueue());
    });
  }

  @override
  void dispose() {
    _queueSub?.cancel();
    super.dispose();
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

  void _refreshQueue() {
    setState(() => _queueModel.refreshFromQueue());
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
      textDirection: Directionality.of(context),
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
              Text(
                AppLocalizations.of(context)!.liveQueueTracking,
                style: TextStyle(
                  color: Color(0xFF0F6B6E),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
              InkWell(
                onTap: _refreshQueue,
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
                    children: [
                      Text(
                        AppLocalizations.of(context)!.liveUpdate,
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
                              LocaleCubit.dv(_queueModel.specialty),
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
                                Text(
                                  AppLocalizations.of(context)!.yourNumber,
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
                                  AppLocalizations.of(context)!.nowServing(
                                      _queueModel.currentServingNumber),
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
                const SizedBox(height: 24),
                Text(
                  AppLocalizations.of(context)!.waitingRoomOrder,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
