import 'package:intl/intl.dart';

abstract final class AminoDateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('EEEE, MMM d').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  static String getGreetingPeriod() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  static List<DateTime> getWeekDays(DateTime referenceDate) {
    final monday = referenceDate.subtract(
      Duration(days: referenceDate.weekday - 1),
    );
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  static String dayName(DateTime date) {
    return DateFormat('E').format(date);
  }

  static String dayNumber(DateTime date) {
    return DateFormat('d').format(date);
  }
}
