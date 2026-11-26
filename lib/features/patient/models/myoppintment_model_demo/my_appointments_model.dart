import 'package:flutter/material.dart';
import 'package:tabibak/core/storage/hive_service.dart';
import 'my_appointments_demo.dart';

class MyAppointmentsModel {
  int selectedTabIndex;
  List upcomingAppointments;
  List activeQueues;
  List cancelledAppointments;

  MyAppointmentsModel({
    this.selectedTabIndex = 0,
    List? upcomingAppointments,
    List? activeQueues,
    List? cancelledAppointments,
  })  : upcomingAppointments = upcomingAppointments ?? [],
        activeQueues = activeQueues ?? [],
        cancelledAppointments = cancelledAppointments ?? [];

  static String safeStr(dynamic value, String fallback) {
    if (value == null) return fallback;
    final s = value.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  Future<void> loadFromHive() async {
    final savedUpcoming = HiveService.getUpcomingAppointments();
    final savedQueues = HiveService.getActiveQueues();
    final savedCancelled = HiveService.getCancelledAppointments();

    if (savedUpcoming.isEmpty &&
        savedQueues.isEmpty &&
        savedCancelled.isEmpty) {
      upcomingAppointments = MyAppointmentsDemo.defaultUpcomingMaps()
          .map((e) => Map.from(e as Map))
          .toList();
      activeQueues = MyAppointmentsDemo.defaultActiveQueueMaps()
          .map((e) => Map.from(e as Map))
          .toList();
      cancelledAppointments = [];
      await persistAll();
    } else {
      upcomingAppointments = savedUpcoming.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        final colorValue = m['statusColorValue'] as int?;
        final isQueue = m['hasQueue'] == true;
        final statusText = safeStr(m['statusText'], 'مؤكد');
        final primaryButtonText = safeStr(
          m['primaryButtonText'],
          isQueue ? 'تتبع الطابور اللحظي' : 'أكمل الدفع',
        );

        return {
          ...m,
          'id': safeStr(m['id'], '0'),
          'doctorName': safeStr(m['doctorName'], 'د. أحمد حسام'),
          'specialty': safeStr(m['specialty'], 'استشاري الباطنية'),
          'location': safeStr(m['location'], 'شبين الكوم - برج الأطباء'),
          'doctorIcon': safeStr(m['doctorIcon'], '👨‍⚕️'),
          'statusText': statusText,
          'statusColor': m['statusColor'] is Color
              ? m['statusColor']
              : Color(colorValue ?? 0xFF27AE60),
          'dateTimeText':
              safeStr(m['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
          'hasQueue': isQueue,
          'queueText': safeStr(m['queueText'], 'دورك الحالي: رقم 4'),
          'totalQueueText': safeStr(m['totalQueueText'], 'من 12'),
          'progressValue':
              ((m['progressValue'] as num?) ?? (4 / 12)).toDouble(),
          'primaryButtonText': primaryButtonText,
          'primaryButtonIcon': m['primaryButtonIcon'] is IconData
              ? m['primaryButtonIcon']
              : (isQueue ? Icons.location_on_outlined : Icons.payment_outlined),
          'consultationFee':
              ((m['consultationFee'] as num?) ?? 350.0).toDouble(),
        };
      }).toList();

      activeQueues = savedQueues.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        return {
          ...m,
          'id': safeStr(m['id'], '201'),
          'doctorName': safeStr(m['doctorName'], 'د. آلاء عبدالرحمن'),
          'specialty': safeStr(m['specialty'], 'استشاري النساء والتوليد'),
          'doctorIcon': safeStr(m['doctorIcon'], '👩‍⚕️'),
          'requestedDate':
              safeStr(m['requestedDate'], 'اليوم - السبت 12 أكتوبر'),
          'statusText':
              safeStr(m['statusText'], 'في انتظار إتاحة موعد من ملغي...'),
          'queueBannerText': safeStr(
              m['queueBannerText'], 'أنت الآن في قائمة الانتظار الذكية 🔔'),
          'consultationFee':
              ((m['consultationFee'] as num?) ?? 350.0).toDouble(),
        };
      }).toList();

      cancelledAppointments = savedCancelled.map((rawItem) {
        final m = rawItem is Map ? Map.from(rawItem) : <dynamic, dynamic>{};
        return {
          ...m,
          'id': safeStr(m['id'], '0'),
          'doctorName': safeStr(m['doctorName'], 'د. أحمد حسام'),
          'specialty': safeStr(m['specialty'], 'استشاري الباطنية'),
          'dateTimeText':
              safeStr(m['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
          'doctorIcon': safeStr(m['doctorIcon'], '👨‍⚕️'),
          'statusText': safeStr(m['statusText'], 'ملغي'),
          'statusType': safeStr(m['statusType'], 'cancelled'),
        };
      }).toList();
    }
  }

  Future<void> persistAll() async {
    final serializableUpcoming = upcomingAppointments.map((item) {
      final copy = Map.from(item as Map);
      final col = copy.remove('statusColor');
      copy.remove('primaryButtonIcon');
      if (col is Color) {
        copy['statusColorValue'] = col.toARGB32();
      }
      return copy;
    }).toList();

    await HiveService.saveUpcomingAppointments(serializableUpcoming);
    await HiveService.saveActiveQueues(activeQueues);
    await HiveService.saveCancelledAppointments(cancelledAppointments);
  }

  Future<void> cancelAppointment(Map appointment) async {
    upcomingAppointments.removeWhere((item) => item['id'] == appointment['id']);
    cancelledAppointments.add({
      'id': safeStr(appointment['id'], '0'),
      'doctorName': safeStr(appointment['doctorName'], 'د. أحمد حسام'),
      'specialty': safeStr(appointment['specialty'], 'استشاري الباطنية'),
      'dateTimeText':
          safeStr(appointment['dateTimeText'], 'السبت 12 أكتوبر - 04:30 م'),
      'doctorIcon': safeStr(appointment['doctorIcon'], '👨‍⚕️'),
      'statusText': 'ملغي',
      'statusType': 'cancelled',
    });
    await persistAll();
  }

  Future<void> updateAppointmentDateTime(
      String appointmentId, String newDateTime) async {
    final index =
        upcomingAppointments.indexWhere((item) => item['id'] == appointmentId);
    if (index != -1) {
      upcomingAppointments[index]['dateTimeText'] =
          safeStr(newDateTime, 'السبت 12 أكتوبر - 04:30 م');
    }
    await persistAll();
  }

  Future<void> leaveQueue(Map queueItem) async {
    activeQueues.removeWhere((item) => item['id'] == queueItem['id']);
    await persistAll();
  }
}
