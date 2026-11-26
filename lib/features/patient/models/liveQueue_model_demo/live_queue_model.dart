import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'package:tabibak/features/patient/models/appointmemt_model_demo/appointment_model.dart';
import 'live_queue_demo.dart';

class LiveQueueModel {
  bool isAlertEnabled;
  bool isDelayed10Min;

  int myTicketNumber;
  int currentServingNumber;
  int totalTickets;

  String doctorName;
  String specialty;
  String location;
  String doctorIcon;

  LiveQueueModel({
    required this.isAlertEnabled,
    required this.isDelayed10Min,
    required this.myTicketNumber,
    required this.currentServingNumber,
    required this.totalTickets,
    required this.doctorName,
    required this.specialty,
    required this.location,
    required this.doctorIcon,
  });

  factory LiveQueueModel.initial({AppointmentModel? appointment}) {
    final appt = appointment;
    return LiveQueueModel(
      isAlertEnabled: HiveService.getQueueAlertEnabled(),
      isDelayed10Min: HiveService.getQueueDelayed10Min(),
      doctorName: (appt != null && appt.doctorName.trim().isNotEmpty)
          ? appt.doctorName.trim()
          : LiveQueueDemo.defaultDoctorName,
      specialty: (appt != null && appt.specialty.trim().isNotEmpty)
          ? appt.specialty.trim()
          : LiveQueueDemo.defaultSpecialty,
      location: (appt != null && appt.location.trim().isNotEmpty)
          ? appt.location.trim()
          : LiveQueueDemo.defaultLocation,
      doctorIcon: (appt != null && appt.doctorIcon.trim().isNotEmpty)
          ? appt.doctorIcon.trim()
          : LiveQueueDemo.defaultDoctorIcon,
      myTicketNumber: LiveQueueDemo.defaultMyTicketNumber,
      currentServingNumber: LiveQueueDemo.defaultCurrentServingNumber,
      totalTickets: LiveQueueDemo.defaultTotalTickets,
    );
  }

  double get queueProgress {
    if (totalTickets <= 0) return 0.0;
    return (currentServingNumber / totalTickets).clamp(0.0, 1.0);
  }

  int get remainingPatients {
    final diff = myTicketNumber - currentServingNumber;
    return diff > 0 ? diff : 0;
  }

  String get remainingBadgeText {
    if (isDelayed10Min) return 'تم تسجيل تأخر 10 دقائق';
    if (remainingPatients <= 0) return 'حان دورك الآن';
    if (remainingPatients == 1) return 'باقي أمامك مريض واحد فقط';
    return 'باقي أمامك $remainingPatients مرضى';
  }

  String get estimatedMinutesText {
    if (remainingPatients <= 0) return 'الآن';
    final base =
        (remainingPatients * LiveQueueDemo.minutesPerPatient).clamp(5, 120);
    final minutes = isDelayed10Min ? base + LiveQueueDemo.delayMinutes : base;
    return '~$minutes دقيقة';
  }

  String get estimatedTimeLabel {
    if (remainingPatients <= 0) return LiveQueueDemo.nowTimeLabel;
    return isDelayed10Min
        ? LiveQueueDemo.delayedEstimatedTimeLabel
        : LiveQueueDemo.normalEstimatedTimeLabel;
  }

  void advanceServingDemo() {
    if (currentServingNumber < totalTickets) {
      currentServingNumber += 1;
    } else {
      currentServingNumber = LiveQueueDemo.defaultCurrentServingNumber;
    }
  }

  Future<void> updateAlertEnabled(bool enabled) async {
    isAlertEnabled = enabled;
    await HiveService.setQueueAlertEnabled(enabled);
  }

  Future<void> confirmDelay10Min() async {
    isDelayed10Min = true;
    await HiveService.setQueueDelayed10Min(true);
  }

  List buildQueueRows() {
    final tickets = [
      currentServingNumber,
      currentServingNumber + 1,
      myTicketNumber,
      myTicketNumber + 1,
    ];

    return List.generate(tickets.length, (index) {
      final num = tickets[index];
      final isMine = num == myTicketNumber;
      final isInside = num == currentServingNumber;

      String title;
      String statusLabel;
      Color statusColor;
      Color statusBgColor;

      if (isMine && isInside) {
        title = 'أنت';
        statusLabel = 'حان دورك الآن 🎯';
        statusColor = AppColors.primary;
        statusBgColor = const Color(0xFFEAF5F5);
      } else if (isMine) {
        title = 'أنت';
        statusLabel = 'دورك أنت 🎯';
        statusColor = Colors.white;
        statusBgColor = AppColors.primary;
      } else if (num < currentServingNumber) {
        title = 'تذكرة #$num';
        statusLabel = 'تمت الخدمة ✅';
        statusColor = const Color(0xFF2E7D6B);
        statusBgColor = const Color(0xFFEAF6F2);
      } else if (isInside) {
        title = 'تذكرة #$num';
        statusLabel = 'بالداخل الآن 🩺';
        statusColor = AppColors.primary;
        statusBgColor = const Color(0xFFEAF5F5);
      } else if (num < myTicketNumber) {
        title = 'تذكرة #$num';
        statusLabel = 'المريض التالي ⏳';
        statusColor = const Color(0xFF8A6D3B);
        statusBgColor = const Color(0xFFFCF8E3);
      } else {
        title = 'تذكرة #$num';
        statusLabel = 'المريض التالي 🏆';
        statusColor = const Color(0xFF4F6D7A);
        statusBgColor = const Color(0xFFEEF5F6);
      }

      return {
        'ticketNumber': '$num',
        'title': title,
        'statusLabel': statusLabel,
        'statusColor': statusColor,
        'statusBgColor': statusBgColor,
        'isCurrent': isMine,
      };
    });
  }
}
