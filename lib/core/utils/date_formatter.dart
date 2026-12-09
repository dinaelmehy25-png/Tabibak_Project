import 'package:intl/intl.dart';
import '../../core/localization/locale_cubit.dart';

/// Remember to call `initializeDateFormatting('ar')` once at startup if you
/// use Arabic month / day names (done in initDependencies).
class DateFormatter {
  DateFormatter._();

  /// 05:00 م
  static String time(DateTime d, {String locale = 'ar'}) =>
      DateFormat('hh:mm a', locale).format(d);

  /// الخميس 15 أكتوبر
  static String dayMonth(DateTime d, {String locale = 'ar'}) =>
      DateFormat('EEEE d MMMM', locale).format(d);

  /// الخميس 15 أكتوبر - 05:00 م
  static String dateTime(DateTime d, {String locale = 'ar'}) =>
      '${dayMonth(d, locale: locale)} - ${time(d, locale: locale)}';

  static String relative(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.inMinutes < 1) return LocaleCubit.strings.now;
    if (diff.inMinutes < 60) return LocaleCubit.strings.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return LocaleCubit.strings.hoursAgo(diff.inHours);
    if (diff.inDays == 1) return LocaleCubit.strings.yesterday;
    return LocaleCubit.strings.daysAgo(diff.inDays);
  }
}
