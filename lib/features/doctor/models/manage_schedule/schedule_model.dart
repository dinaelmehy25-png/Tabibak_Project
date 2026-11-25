import 'package:equatable/equatable.dart';

/// One working day. [start] / [end] are minutes from midnight (16:00 = 960).
class WorkDayModel extends Equatable {
  const WorkDayModel({
    required this.key,
    required this.name,
    required this.open,
    required this.start,
    required this.end,
  });

  final String key; // sat, sun, mon, tue, wed, thu, fri
  final String name;
  final bool open;
  final int start;
  final int end;

  /// An open day whose end time is not after its start time.
  bool get invalid => open && end <= start;

  /// How many visits fit in this day for a visit length of [durationMinutes].
  int capacity(int durationMinutes) =>
      end > start ? (end - start) ~/ durationMinutes : 0;

  WorkDayModel copyWith({bool? open, int? start, int? end}) => WorkDayModel(
        key: key,
        name: name,
        open: open ?? this.open,
        start: start ?? this.start,
        end: end ?? this.end,
      );

  Map<String, dynamic> toMap() =>
      {'key': key, 'name': name, 'open': open, 'start': start, 'end': end};

  factory WorkDayModel.fromMap(Map<String, dynamic> m) => WorkDayModel(
        key: m['key'] as String,
        name: m['name'] as String,
        open: m['open'] as bool,
        start: m['start'] as int,
        end: m['end'] as int,
      );

  @override
  List<Object?> get props => [key, name, open, start, end];
}

/// A day off (holiday / exception).
class VacationModel extends Equatable {
  const VacationModel({required this.id, required this.title, required this.date});

  final int id;
  final String title;
  final DateTime date;

  bool sameDay(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  Map<String, dynamic> toMap() =>
      {'id': id, 'title': title, 'date': date.toIso8601String()};

  factory VacationModel.fromMap(Map<String, dynamic> m) => VacationModel(
        id: m['id'] as int,
        title: m['title'] as String,
        date: DateTime.parse(m['date'] as String),
      );

  @override
  List<Object?> get props => [id, title, date];
}

/// The doctor's whole schedule settings (stored in Hive: box
/// `HiveService.doctors`, key `schedule:<doctorId>`).
class ScheduleModel extends Equatable {
  const ScheduleModel({
    required this.duration,
    required this.maxPatients,
    required this.emergencyClosed,
    required this.days,
    this.vacations = const [],
    this.nextVacationId = 1,
  });

  static const durations = <int>[15, 20, 30];
  static const minPatients = 1;
  static const maxPatientsLimit = 60;

  static const _week = <(String, String)>[
    ('sat', 'السبت'),
    ('sun', 'الأحد'),
    ('mon', 'الإثنين'),
    ('tue', 'الثلاثاء'),
    ('wed', 'الأربعاء'),
    ('thu', 'الخميس'),
    ('fri', 'الجمعة'),
  ];

  /// 4 PM - 9 PM, Friday closed.
  static List<WorkDayModel> defaultDays() => [
        for (final d in _week)
          WorkDayModel(
            key: d.$1,
            name: d.$2,
            open: d.$1 != 'fri',
            start: 16 * 60,
            end: 21 * 60,
          ),
      ];

  /// Default settings. Vacations are kept when you reset.
  factory ScheduleModel.defaults({
    List<VacationModel> vacations = const [],
    int nextVacationId = 1,
  }) =>
      ScheduleModel(
        duration: 20,
        maxPatients: 20,
        emergencyClosed: false,
        days: defaultDays(),
        vacations: vacations,
        nextVacationId: nextVacationId,
      );

  final int duration; // minutes per visit (15 / 20 / 30)
  final int maxPatients; // per day
  final bool emergencyClosed;
  final List<WorkDayModel> days;
  final List<VacationModel> vacations;
  final int nextVacationId;

  // ── Rules ───────────────────────────────────────────────────────────────
  int get activeDays => days.where((d) => d.open).length;

  double get weeklyHours => days
      .where((d) => d.open && d.end > d.start)
      .fold(0.0, (sum, d) => sum + (d.end - d.start) / 60);

  int get dayErrors => days.where((d) => d.invalid).length;

  bool get maxInvalid =>
      maxPatients < minPatients || maxPatients > maxPatientsLimit;

  /// Capacity of the longest open day.
  int get maxCapacity => days.where((d) => d.open).fold(
      0, (best, d) => d.capacity(duration) > best ? d.capacity(duration) : best);

  /// Number of problems that block saving.
  int get errors => dayErrors + (maxInvalid ? 1 : 0);

  ScheduleModel copyWith({
    int? duration,
    int? maxPatients,
    bool? emergencyClosed,
    List<WorkDayModel>? days,
    List<VacationModel>? vacations,
    int? nextVacationId,
  }) =>
      ScheduleModel(
        duration: duration ?? this.duration,
        maxPatients: maxPatients ?? this.maxPatients,
        emergencyClosed: emergencyClosed ?? this.emergencyClosed,
        days: days ?? this.days,
        vacations: vacations ?? this.vacations,
        nextVacationId: nextVacationId ?? this.nextVacationId,
      );

  Map<String, dynamic> toMap() => {
        'duration': duration,
        'maxPatients': maxPatients,
        'emergencyClosed': emergencyClosed,
        'days': days.map((d) => d.toMap()).toList(),
        'vacations': vacations.map((v) => v.toMap()).toList(),
        'nextVacationId': nextVacationId,
      };

  /// [m] must be a `Map<String, dynamic>`. Hive returns `Map<dynamic, dynamic>`,
  /// so convert first: `Map<String, dynamic>.from(raw as Map)`.
  factory ScheduleModel.fromMap(Map<String, dynamic> m) => ScheduleModel(
        duration: m['duration'] as int,
        maxPatients: m['maxPatients'] as int,
        emergencyClosed: m['emergencyClosed'] as bool,
        days: (m['days'] as List)
            .map((e) => WorkDayModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        vacations: ((m['vacations'] as List?) ?? const [])
            .map((e) => VacationModel.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        nextVacationId: (m['nextVacationId'] as int?) ?? 1,
      );

  @override
  List<Object?> get props =>
      [duration, maxPatients, emergencyClosed, days, vacations, nextVacationId];
}
