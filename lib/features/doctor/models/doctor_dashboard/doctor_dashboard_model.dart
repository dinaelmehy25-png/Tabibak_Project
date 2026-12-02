import 'package:equatable/equatable.dart';

import 'package:tabibak/core/models/queue_ticket_model.dart';
import 'package:tabibak/features/assistant/models/queue_control_model.dart';
import 'package:tabibak/features/doctor/models/doctor_publish_model.dart';
import 'package:tabibak/features/doctor/models/edit_doctor_profile/doctor_profile_model.dart';
import 'package:tabibak/features/doctor/models/manage_schedule/schedule_model.dart';

/// بيانات لوحة تحكم الدكتور.
class DoctorDashboardModel extends Equatable {
  const DoctorDashboardModel({
    required this.doctorName,
    required this.clinicName,
    required this.clinicOpen,
    required this.casesTotal,
    required this.casesDone,
    required this.avgVisitMinutes,
    required this.appointmentMinutes,
    required this.todayCollection,
    required this.dailyGoal,
    required this.weekCollection,
    required this.weeklyGoal,
    this.workingHours = const [],
  });

  final String doctorName;
  final String clinicName;
  final bool clinicOpen;

  /// إجمالي حالات النهارده، وعدد اللي اتكشف عليهم.
  final int casesTotal;
  final int casesDone;

  /// متوسط زمن الكشف، ومدة الموعد المحددة (بالدقايق).
  final int avgVisitMinutes;
  final int appointmentMinutes;

  /// التحصيل (بالجنيه) والهدف، لحساب شريط التقدم.
  final int todayCollection;
  final int dailyGoal;
  final int weekCollection;
  final int weeklyGoal;

  final List<DashboardWorkingHours> workingHours;

  // ── Derived ────────────────────────────────────────────────────────────
  int get casesWaiting => (casesTotal - casesDone).clamp(0, casesTotal);

  double get casesProgress => _ratio(casesDone, casesTotal);
  double get dailyProgress => _ratio(todayCollection, dailyGoal);
  double get weeklyProgress => _ratio(weekCollection, weeklyGoal);

  /// أول حرفين للأفاتار (د. أحمد محمود -> "أم"؛ د. أحمد -> "أح").
  String get initials {
    final parts = doctorName
        .replaceFirst(RegExp(r'^د\.?\s*'), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      final w = parts.first;
      return w.length >= 2 ? w.substring(0, 2) : w;
    }
    return parts[0].substring(0, 1) + parts[1].substring(0, 1);
  }

  String get firstName {
    final parts = doctorName.trim().split(RegExp(r'\s+'));
    // "د. أحمد محمود" -> "د. أحمد"
    if (parts.length >= 2 && parts.first.startsWith('د')) {
      return '${parts[0]} ${parts[1]}';
    }
    return parts.first;
  }

  /// ساعات عمل اليوم المطلوب، أو null لو مفيش.
  DashboardWorkingHours? hoursFor(DateTime day) {
    for (final h in workingHours) {
      if (h.weekday == day.weekday) return h;
    }
    return null;
  }

  /// "4,500".
  static String formatNumber(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'),
        (m) => '${m[1]},',
      );

  static double _ratio(int a, int b) => b <= 0 ? 0 : (a / b).clamp(0.0, 1.0);

  DoctorDashboardModel copyWith({bool? clinicOpen}) => DoctorDashboardModel(
        doctorName: doctorName,
        clinicName: clinicName,
        clinicOpen: clinicOpen ?? this.clinicOpen,
        casesTotal: casesTotal,
        casesDone: casesDone,
        avgVisitMinutes: avgVisitMinutes,
        appointmentMinutes: appointmentMinutes,
        todayCollection: todayCollection,
        dailyGoal: dailyGoal,
        weekCollection: weekCollection,
        weeklyGoal: weeklyGoal,
        workingHours: workingHours,
      );

  factory DoctorDashboardModel.fromMap(Map<dynamic, dynamic> m) =>
      DoctorDashboardModel(
        doctorName: m['doctor_name'] as String? ?? '',
        clinicName: m['clinic_name'] as String? ?? '',
        clinicOpen: m['clinic_open'] as bool? ?? true,
        casesTotal: m['cases_total'] as int? ?? 0,
        casesDone: m['cases_done'] as int? ?? 0,
        avgVisitMinutes: m['avg_visit_minutes'] as int? ?? 0,
        appointmentMinutes: m['appointment_minutes'] as int? ?? 15,
        todayCollection: m['today_collection'] as int? ?? 0,
        dailyGoal: m['daily_goal'] as int? ?? 0,
        weekCollection: m['week_collection'] as int? ?? 0,
        weeklyGoal: m['weekly_goal'] as int? ?? 0,
        workingHours: ((m['working_hours'] as List?) ?? const [])
            .map((e) => DashboardWorkingHours.fromMap(e as Map))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'doctor_name': doctorName,
        'clinic_name': clinicName,
        'clinic_open': clinicOpen,
        'cases_total': casesTotal,
        'cases_done': casesDone,
        'avg_visit_minutes': avgVisitMinutes,
        'appointment_minutes': appointmentMinutes,
        'today_collection': todayCollection,
        'daily_goal': dailyGoal,
        'week_collection': weekCollection,
        'weekly_goal': weeklyGoal,
        'working_hours': workingHours.map((e) => e.toMap()).toList(),
      };

  /// لوحة التحكم من طابور اليوم الحقيقي (المشترك على Firestore):
  /// الحالات = كل تذاكر الطابور، التحصيل = مجموع رسوم اللي اتكشف عليهم فعلاً،
  /// وحالة فتح/غلق العيادة هي نفس حالة الطابور اللي المساعد والمريض شايفينها.
  /// [weekTotal] بيجي من ClinicSyncService.weekCashTotal (آخر 7 أيام).
  /// [profile] و[schedule] من Hive (شاشة البروفايل وشاشة الجدول).
  factory DoctorDashboardModel.fromQueue(
    QueueControlModel q, {
    DoctorProfileModel? profile,
    ScheduleModel? schedule,
    int weekTotal = 0,
  }) {
    final demo = DoctorDashboardModel.demo();
    final workingHours = <DashboardWorkingHours>[
      for (final d in (schedule ?? ScheduleModel.defaults()).days)
        if (d.open && d.end > d.start)
          DashboardWorkingHours(
            weekday: DoctorPublishModel.weekdayOfKey(d.key),
            from: DoctorPublishModel.hm(d.start),
            to: DoctorPublishModel.hm(d.end),
          ),
    ];
    return DoctorDashboardModel(
      doctorName: profile?.name ?? demo.doctorName,
      clinicName: (profile?.clinicAddress.isNotEmpty ?? false)
          ? profile!.clinicAddress
          : demo.clinicName,
      clinicOpen: q.clinicOpen,
      casesTotal: (q.current == null ? 0 : 1) +
          (q.next == null ? 0 : 1) +
          q.waiting.length +
          q.done.length +
          q.absent.length,
      casesDone: q.done.length,
      avgVisitMinutes: demo.avgVisitMinutes,
      appointmentMinutes: schedule?.duration ?? demo.appointmentMinutes,
      todayCollection: _collection(q),
      dailyGoal: demo.dailyGoal,
      weekCollection: weekTotal,
      weeklyGoal: demo.weeklyGoal,
      workingHours: workingHours,
    );
  }

  /// تحصيل النهارده: الكاش بعد دخول المريض العيادة (زي cashTotal)،
  /// والأونلاين من لحظة الحجز والدفع، يعني أي تذكرة أونلاين في الطابور
  /// (جوه أو منتظر أو خلّص أو غايب) فلوسها اتدفعت فعلاً.
  static int _collection(QueueControlModel q) {
    final online = [
      if (q.current != null) q.current!,
      if (q.next != null) q.next!,
      ...q.waiting,
      ...q.done,
      ...q.absent,
    ].where((e) => e.payment == PaymentKind.online).fold<int>(0, (s, e) => s + e.fee);
    return q.cashTotal + online;
  }

  /// بيانات تجريبية مطابقة للشاشة (لحد ما الـ API يتوصل).
  factory DoctorDashboardModel.demo() => DoctorDashboardModel(
        doctorName: 'د. أحمد',
        clinicName: 'عيادة الباطنية - المنوفية',
        clinicOpen: true,
        casesTotal: 15,
        casesDone: 8,
        avgVisitMinutes: 12,
        appointmentMinutes: 15,
        todayCollection: 4500,
        dailyGoal: 7500,
        weekCollection: 28400,
        weeklyGoal: 47000,
        // كل أيام الأسبوع بنفس الساعات في الديمو (زي الشاشة الأصلية).
        workingHours: [
          for (var d = 1; d <= 7; d++)
            DashboardWorkingHours(weekday: d, from: '04:00 م', to: '09:00 م'),
        ],
      );

  @override
  List<Object?> get props => [
        doctorName,
        clinicName,
        clinicOpen,
        casesTotal,
        casesDone,
        avgVisitMinutes,
        appointmentMinutes,
        todayCollection,
        dailyGoal,
        weekCollection,
        weeklyGoal,
        workingHours,
      ];
}

/// ساعات العمل ليوم واحد. [weekday] زي DateTime.weekday (1 = الإثنين ... 7 = الأحد).
class DashboardWorkingHours extends Equatable {
  const DashboardWorkingHours({
    required this.weekday,
    required this.from,
    required this.to,
  });

  final int weekday;

  /// مثال: "04:00 م".
  final String from;
  final String to;

  factory DashboardWorkingHours.fromMap(Map<dynamic, dynamic> m) =>
      DashboardWorkingHours(
        weekday: m['weekday'] as int? ?? 1,
        from: m['from'] as String? ?? '',
        to: m['to'] as String? ?? '',
      );

  Map<String, dynamic> toMap() =>
      {'weekday': weekday, 'from': from, 'to': to};

  @override
  List<Object?> get props => [weekday, from, to];
}