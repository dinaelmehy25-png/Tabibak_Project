import 'package:tabibak/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:tabibak/core/services/clinic_sync_service.dart';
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

  /// طابور مين بنتابع: مفتاح دكتور الموعد (من doctorId المحفوظ على الحجز)،
  /// وإلا 'clinic' (الطابور المشترك القديم) — حجوزات ما قبل الفصل بتفضل
  /// شغالة على الطابور المشترك زي ما هي.
  String queueDoctorKey;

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
    this.queueDoctorKey = 'clinic',
  });

  // متوسط مدة الكشف وقيمة التأخير (ثوابت تقديرية)
  static const int minutesPerPatient = 15;
  static const int delayMinutes = 10;

  factory LiveQueueModel.initial({AppointmentModel? appointment}) {
    final appt = appointment;
    // بيانات الدكتور من الحجز نفسه، أو من آخر حجز مؤكد، وإلا الافتراضي القديم
    final fallback = _latestQueuedAppointment();
    String pick(String? a, String? b, String c) {
      if (a != null && a.trim().isNotEmpty) return a.trim();
      if (b != null && b.trim().isNotEmpty) return b.trim();
      return c;
    }

    final model = LiveQueueModel(
      isAlertEnabled: HiveService.getQueueAlertEnabled(),
      isDelayed10Min: HiveService.getQueueDelayed10Min(),
      queueDoctorKey:
          ClinicSyncService.queueDoctorKey(fallback?['doctorId']?.toString()),
      doctorName: pick(appt?.doctorName, fallback?['doctorName']?.toString(),
          LiveQueueDemo.defaultDoctorName),
      specialty: pick(appt?.specialty, fallback?['specialty']?.toString(),
          LiveQueueDemo.defaultSpecialty),
      location: pick(appt?.location, fallback?['location']?.toString(),
          LiveQueueDemo.defaultLocation),
      doctorIcon: pick(appt?.doctorIcon, fallback?['doctorIcon']?.toString(),
          LiveQueueDemo.defaultDoctorIcon),
      myTicketNumber: _myTicketNumber(appt, fallback),
      currentServingNumber: 0,
      totalTickets: 0,
    );
    model.refreshFromQueue();
    return model;
  }

  /// آخر موعد مؤكد (ليه رقم في الطابور) من مواعيد المريض.
  static Map? _latestQueuedAppointment() {
    for (final raw in HiveService.getUpcomingAppointments()) {
      if (raw is Map && raw['hasQueue'] == true) return raw;
    }
    return null;
  }

  /// رقم تذكرة المريض: من الحجز المعروض، أو من آخر حجز مؤكد.
  static int _myTicketNumber(AppointmentModel? appt, Map? fallback) {
    final fromAppt = int.tryParse(appt?.queueNumber ?? '');
    if (fromAppt != null) return fromAppt;
    if (fallback != null) {
      final n = fallback['queueNumber'];
      if (n is num) return n.toInt();
      final parsed = int.tryParse('$n');
      if (parsed != null) return parsed;
      // «دورك الحالي: رقم 7» → 7
      final match =
          RegExp(r'(\d+)').firstMatch(fallback['queueText']?.toString() ?? '');
      if (match != null) return int.parse(match.group(1)!);
    }
    return 0;
  }

  /// قراءة طابور النهارده من Hive (بيتزامن مع Firestore عن طريق
  /// ClinicSyncService، فبيتحدث لحظيًا مع شاشة المساعد). كل دكتور ليه
  /// كاش لوحده (queueCacheKey)، والطابور المشترك القديم فاضل بمفتاحه.
  Map? _queueMap() {
    final raw = HiveService.box(HiveService.queue)
        .get(ClinicSyncService.queueCacheKey(queueDoctorKey));
    return raw is Map ? raw : null;
  }

  static int? _numOf(Object? entry) {
    if (entry is! Map) return null;
    return (entry['number'] as num?)?.toInt();
  }

  /// يعيد حساب «اللي جوه دلوقتي» وإجمالي التذاكر من الطابور الحقيقي.
  /// بتتنادى أول ما الشاشة تتفتح ومع أي تغيير في الطابور.
  void refreshFromQueue() {
    final q = _queueMap();
    if (q == null) return;

    final current = _numOf(q['current']);
    final done = [
      for (final e in (q['done'] as List? ?? const [])) _numOf(e),
    ].whereType<int>().toList();
    final waiting = [
      for (final e in (q['waiting'] as List? ?? const [])) _numOf(e),
    ].whereType<int>().toList();
    final next = _numOf(q['next']);
    final absent = [
      for (final e in (q['absent'] as List? ?? const [])) _numOf(e),
    ].whereType<int>().toList();

    // اللي بيتكشف عليه دلوقتي، وإلا آخر واحد خلّص
    currentServingNumber = current ?? (done.isNotEmpty ? done.first : 0);

    // إجمالي التذاكر = أكبر رقم اتسحب النهارده
    final all = [
      if (current != null) current,
      if (next != null) next,
      ...waiting,
      ...done,
      ...absent,
      myTicketNumber,
    ];
    totalTickets = all.fold<int>(0, (m, n) => n > m ? n : m);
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
    final base = (remainingPatients * minutesPerPatient).clamp(5, 120);
    final minutes = isDelayed10Min ? base + delayMinutes : base;
    return '~$minutes دقيقة';
  }

  /// «(05:15 م)» محسوبة من الوقت الحالي + عدد المنتظرين.
  String get estimatedTimeLabel {
    if (remainingPatients <= 0) return '';
    final base = (remainingPatients * minutesPerPatient).clamp(5, 120);
    final minutes = isDelayed10Min ? base + delayMinutes : base;
    final t = DateTime.now().add(Duration(minutes: minutes));
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final hh = h.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '($hh:$mm ${t.hour >= 12 ? 'م' : 'ص'})';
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
