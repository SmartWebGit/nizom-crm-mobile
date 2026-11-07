/// The backend is moving DateTime -> DateOnly, so a date may arrive as a [DateTime], an ISO datetime,
/// `YYYY-MM-DD`, or `DD-MM-YYYY` / `DD.MM.YYYY`. Always parse through [parseDate]; a bare
/// `DateTime.parse` rejects day-first strings.
DateTime? parseDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is! String || value.isEmpty) return null;

  final dayFirst = RegExp(r'^(\d{2})[-.](\d{2})[-.](\d{4})$').firstMatch(value);
  if (dayFirst != null) {
    final day = int.parse(dayFirst.group(1)!);
    final month = int.parse(dayFirst.group(2)!);
    final year = int.parse(dayFirst.group(3)!);
    final date = DateTime(year, month, day);
    // `DateTime` rolls 31.02 over to March; treat that as invalid input instead.
    return date.month == month && date.day == day ? date : null;
  }
  return DateTime.tryParse(value);
}

/// `DD.MM.YYYY`, or an em dash when the value is empty or not a date.
String formatDate(Object? value) {
  final date = parseDate(value);
  if (date == null) return '—';
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}
