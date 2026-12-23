import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A calendar month the group has lessons in (`GET /api/Journal/{groupId}/months`).
class JournalMonth implements JournalPeriod, Comparable<JournalMonth> {
  const JournalMonth(this.year, this.month);

  /// The `monthName` of the payload is Tajik only, so it is ignored: the title is built from
  /// [year] and [month] in the app's language.
  factory JournalMonth.fromJson(Map<String, dynamic> json) => JournalMonth(
    (json['year'] as num?)?.toInt() ?? 0,
    (json['month'] as num?)?.toInt() ?? 0,
  );

  /// The month of [date], as a calendar date.
  factory JournalMonth.of(DateTime date) => JournalMonth(date.year, date.month);

  /// The current month by Dushanbe's calendar, not the phone's.
  factory JournalMonth.currentInDushanbe() =>
      JournalMonth.of(parseDate(dushanbeToday())!);

  final int year;

  /// 1..12.
  final int month;

  @override
  DateTime get from => DateTime(year, month);
  @override
  DateTime get to => DateTime(year, month + 1, 0);

  @override
  Map<String, dynamic> get query => {'year': year, 'month': month};

  @override
  String label(AppLocalizations l10n) => formatMonthYear(l10n, month, year);

  @override
  String stepLabel(AppLocalizations l10n, {required bool last}) =>
      formatMonthShort(l10n, month);

  @override
  int compareTo(JournalMonth other) => year != other.year
      ? year.compareTo(other.year)
      : month.compareTo(other.month);

  @override
  bool operator ==(Object other) =>
      other is JournalMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => 'JournalMonth($year-$month)';
}

/// The last [count] months of [months] up to [current], oldest first: the month tabs of a group's
/// rating and of a student's lessons (a coming month has nothing to show yet). Four is what
/// `AppSegmented` holds.
List<JournalMonth> recentPastMonths(
  Iterable<JournalMonth> months,
  JournalMonth current, {
  int count = 4,
}) {
  final past = [
    for (final item in months)
      if (item.compareTo(current) <= 0) item,
  ]..sort();
  return past.length > count ? past.sublist(past.length - count) : past;
}
