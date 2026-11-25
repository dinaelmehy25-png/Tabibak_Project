import 'schedule_model.dart';

/// Demo schedule saved in Hive the first time the screen opens.
/// TODO: delete when the schedule comes from the real doctor sign-up.
class ScheduleDemo {
  ScheduleDemo._();

  static ScheduleModel schedule() {
    final base = ScheduleModel.defaults();
    final days = [
      for (final d in base.days)
        if (d.key == 'tue')
          d.copyWith(start: 17 * 60)
        else if (d.key == 'thu')
          d.copyWith(end: 20 * 60)
        else
          d,
    ];
    final now = DateTime.now();
    final inTwoWeeks = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 14));
    return base.copyWith(
      days: days,
      vacations: [
        VacationModel(id: 1, title: 'إجازة تجريبية', date: inTwoWeeks),
      ],
      nextVacationId: 2,
    );
  }
}
