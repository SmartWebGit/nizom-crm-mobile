/// What can be picked in an `AppMonthCalendar`: the days from [first] to [last], and inside them
/// only the months [monthAllowed] lets through (the journal offers only months with lessons).
class AppCalendarRange {
  const AppCalendarRange({
    required this.first,
    required this.last,
    this.monthAllowed,
  });

  final DateTime first;
  final DateTime last;
  final bool Function(DateTime month)? monthAllowed;

  DateTime get firstMonth => DateTime(first.year, first.month);
  DateTime get lastMonth => DateTime(last.year, last.month);

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  bool hasDay(DateTime day) =>
      !_dayOf(day).isBefore(_dayOf(first)) &&
      !_dayOf(day).isAfter(_dayOf(last));

  bool hasMonth(DateTime month) =>
      !month.isBefore(firstMonth) &&
      !month.isAfter(lastMonth) &&
      (monthAllowed?.call(month) ?? true);

  bool hasYear(int year) {
    if (year < first.year || year > last.year) return false;
    if (monthAllowed == null) return true;
    return monthsOf(year).isNotEmpty;
  }

  /// The months of [year] that can be picked.
  Iterable<DateTime> monthsOf(int year) =>
      [for (var month = 1; month <= 12; month++) DateTime(year, month)]
          .where(hasMonth);

  /// [month], or the nearest end of the range when it is outside.
  DateTime clampMonth(DateTime month) {
    if (month.isBefore(firstMonth)) return firstMonth;
    if (month.isAfter(lastMonth)) return lastMonth;
    return month;
  }

  /// The month to land on after [year] is picked: the same one, or the first that can be picked.
  DateTime monthIn(int year, int month) {
    final wanted = clampMonth(DateTime(year, month));
    if (hasMonth(wanted)) return wanted;
    return monthsOf(year).firstOrNull ?? wanted;
  }
}
