import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabibak/core/storage/hive_service.dart';

import 'appointments_state.dart';

/// منطق الحجز والتأكيد وقايمة الانتظار (كان جوه HiveService).
/// HiveService بقى تخزين بس: القراءة والكتابة. القرارات هنا.
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit() : super(AppointmentsInitial());

  static const _pendingColor = 0xFFF2C94C;
  static const _confirmedColor = 0xFF27AE60;

  /// حجز جديد بحالة "بانتظار الدفع". بيرجّع الـ id.
  Future<String> addPendingAppointment({
    required String doctorName,
    required String specialty,
    required String location,
    required String dateText,
    required String timeText,
    required double consultationFee,
  }) async {
    final current = HiveService.getUpcomingAppointments();
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    current.insert(0, {
      'id': id,
      'doctorName': doctorName,
      'specialty': specialty,
      'location': location,
      'doctorIcon': '👨‍⚕️',
      'statusText': 'بانتظار الدفع',
      'statusColorValue': _pendingColor,
      'dateTimeText': '$dateText - $timeText',
      'dateText': dateText,
      'hasQueue': false,
      'primaryButtonText': 'أكمل الدفع',
      'consultationFee': consultationFee,
    });

    await HiveService.saveUpcomingAppointments(current);
    return id;
  }

  /// بعد الدفع: الحجز يبقى مؤكد، والمريض ياخد رقم في الطابور
  /// (آخر رقم مؤكد لنفس الدكتور في نفس اليوم + 1) بدل 4 من 12 الثابتة.
  Future<void> confirmPaid(String appointmentId) async {
    final current = HiveService.getUpcomingAppointments();
    if (current.isEmpty) return;

    Map<String, dynamic> asMap(dynamic raw) => raw is Map
        ? raw.map((k, v) => MapEntry(k.toString(), v))
        : <String, dynamic>{};

    final target = current
        .map(asMap)
        .firstWhere((m) => m['id'] == appointmentId, orElse: () => {});
    if (target.isEmpty) return;

    final sameDayConfirmed = current.map(asMap).where((m) =>
        m['id'] != appointmentId &&
        m['hasQueue'] == true &&
        m['doctorName'] == target['doctorName'] &&
        (m['dateText'] ?? m['dateTimeText']) ==
            (target['dateText'] ?? target['dateTimeText']));
    final number = sameDayConfirmed.length + 1;

    final updated = [
      for (final raw in current)
        asMap(raw)['id'] == appointmentId
            ? {
                ...asMap(raw),
                'statusText': 'مؤكد',
                'statusColorValue': _confirmedColor,
                'hasQueue': true,
                'queueText': 'دورك الحالي: رقم $number',
                'totalQueueText': 'من $number',
                'progressValue': (number - 1) / number,
              }
            : raw,
    ];

    await HiveService.saveUpcomingAppointments(updated);
  }

  /// الانضمام لقايمة الانتظار الذكية. قايمة واحدة بس (my_active_queues).
  Future<void> joinWaitlist({
    required String doctorName,
    required String specialty,
    required String requestedDate,
    required String consultationType,
    required double consultationFee,
  }) async {
    final current = HiveService.getActiveQueues();

    final alreadyIn = current.any((raw) =>
        raw is Map &&
        raw['doctorName'] == doctorName &&
        raw['requestedDate'] == requestedDate);
    if (alreadyIn) return;

    current.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'doctorName': doctorName,
      'specialty': specialty,
      'doctorIcon': '👨‍⚕️',
      'requestedDate': requestedDate,
      'consultationType': consultationType,
      'joinedAt': DateTime.now().toIso8601String(),
      'statusText': 'في انتظار إتاحة موعد من ملغي...',
      'queueBannerText': 'أنت الآن في قائمة الانتظار الذكية 🔔',
      'consultationFee': consultationFee,
    });

    await HiveService.saveActiveQueues(current);
  }
}
