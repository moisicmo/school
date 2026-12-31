class ApiDate {
  const ApiDate._();

  static const _padding = 2;
  static const _yearPadding = 4;

  static String format(DateTime date) {
    final year = date.year.toString().padLeft(_yearPadding, '0');
    final month = date.month.toString().padLeft(_padding, '0');
    final day = date.day.toString().padLeft(_padding, '0');
    return '$year-$month-$day';
  }
}
