/// The weeks of [month] for a grid of seven columns: each week is seven cells, `null` where the
/// month has no day (before the 1st and after the last). [firstDayOfWeek] counts from Sunday = 0, as
/// `MaterialLocalizations.firstDayOfWeekIndex` does. A calendar that must not change its height from
/// month to month asks for [minWeeks] of 6; the spare ones are empty.
List<List<DateTime?>> monthWeeks(
  DateTime month, {
  required int firstDayOfWeek,
  int minWeeks = 0,
}) {
  final first = DateTime(month.year, month.month);
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final leading = (first.weekday % 7 - firstDayOfWeek + 7) % 7;
  final cells = <DateTime?>[
    for (var i = 0; i < leading; i++) null,
    for (var day = 1; day <= daysInMonth; day++)
      DateTime(month.year, month.month, day),
  ];
  while (cells.length % 7 != 0 || cells.length < minWeeks * 7) {
    cells.add(null);
  }
  return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
}
