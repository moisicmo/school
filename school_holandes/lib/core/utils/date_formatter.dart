import 'package:school_holandes/core/constants/app_strings.dart';

class DateFormatter {
  const DateFormatter._();

  static const _timePadding = 2;

  static String shortDate(DateTime date) {
    final weekday = AppStrings.weekdaysShort[date.weekday - 1];
    final month = AppStrings.monthsShort[date.month - 1];
    return '$weekday ${date.day} $month';
  }

  static String longDate(DateTime date) {
    final weekday = AppStrings.weekdaysLong[date.weekday - 1];
    final month = AppStrings.monthsLong[date.month - 1];
    return AppStrings.longDate(weekday, date.day, month);
  }

  static String time(DateTime date) {
    final hour = date.hour.toString().padLeft(_timePadding, '0');
    final minute = date.minute.toString().padLeft(_timePadding, '0');
    return '$hour:$minute';
  }

  static String relativeLabel(DateTime date, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final day = DateTime(date.year, date.month, date.day);

    if (day == today) return AppStrings.todayAt(time(date));
    if (day == yesterday) return AppStrings.yesterdayLower;
    return '${date.day} ${AppStrings.monthsShort[date.month - 1]}';
  }

  static String dayLabel(DateTime date, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final day = DateTime(date.year, date.month, date.day);

    if (day == today) return AppStrings.today;
    if (day == yesterday) return AppStrings.yesterday;
    return shortDate(date).toUpperCase();
  }

  static String range(DateTime from, DateTime to) {
    final fromMonth = AppStrings.monthsShort[from.month - 1];
    final toMonth = AppStrings.monthsShort[to.month - 1];
    if (from.year == to.year && from.month == to.month) {
      if (from.day == to.day) return '${to.day} $toMonth';
      return '${from.day} – ${to.day} $toMonth';
    }
    return '${from.day} $fromMonth – ${to.day} $toMonth';
  }

  static String numericDate(DateTime date) {
    final day = date.day.toString().padLeft(_timePadding, '0');
    final month = date.month.toString().padLeft(_timePadding, '0');
    return '$day/$month/${date.year}';
  }
}
