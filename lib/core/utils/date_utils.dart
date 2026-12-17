class AppDateUtils {
  AppDateUtils._();

  /// Current date
  static DateTime today() {
    return DateTime.now();
  }

  /// Current date formatted as dd-MM-yyyy
  static String getCurrentDate() {
    final DateTime now = DateTime.now();

    final String day = now.day.toString().padLeft(2, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String year = now.year.toString();

    return '$day-$month-$year';
  }

  /// Current day name in English
  static String getCurrentDay() {
    const List<String> days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[DateTime.now().weekday - 1];
  }

  /// Format any DateTime as dd-MM-yyyy
  static String formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String year = date.year.toString();

    return '$day-$month-$year';
  }

  /// Get day name from DateTime
  static String getDayName(DateTime date) {
    const List<String> days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[date.weekday - 1];
  }

  /// Format date and day together
  static String getDateWithDay() {
    return '${getCurrentDate()} - ${getCurrentDay()}';
  }

  /// Check whether given date is today
  static bool isToday(DateTime date) {
    final DateTime now = DateTime.now();

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Get date after given number of days
  static DateTime addDays(int days) {
    return DateTime.now().add(
      Duration(days: days),
    );
  }

  /// Get formatted future date
  static String getDateAfterDays(int days) {
    return formatDate(addDays(days));
  }
}