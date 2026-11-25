import 'package:nizom_crm_mobile/core/utils/date.dart';

/// A calendar month the group has lessons in (`GET /api/Journal/{groupId}/months`).
class JournalMonth implements Comparable<JournalMonth> {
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
