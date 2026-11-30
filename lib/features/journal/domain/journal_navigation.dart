import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// The month the journal opens on, chosen the way the backend does it for `GET .../month`:
/// the current month if it has lessons, else the latest month before it, else the nearest one
/// after it. `null` when the group has no lessons at all.
JournalMonth? pickDefaultMonth(
  List<JournalMonth> months,
  JournalMonth current,
) {
  if (months.isEmpty) return null;
  final sorted = [...months]..sort();
  if (sorted.contains(current)) return current;
  JournalMonth? latestBefore;
  for (final month in sorted) {
    if (month.compareTo(current) < 0) latestBefore = month;
  }
  return latestBefore ?? sorted.first;
}

/// The lesson on [date] (a calendar day), if the month has one. [lessons] come from the API.
JournalLesson? lessonOnDate(List<JournalLesson> lessons, DateTime date) {
  for (final lesson in lessons) {
    final day = lesson.date;
    if (day != null &&
        day.year == date.year &&
        day.month == date.month &&
        day.day == date.day) {
      return lesson;
    }
  }
  return null;
}

/// The lesson the day screen opens on: the last one that is not after today (Dushanbe), or the
/// first one of the month when all of them are still ahead. [lessons] are in date order, as the
/// API returns them. `null` for an empty month.
JournalLesson? pickDefaultLesson(List<JournalLesson> lessons) {
  if (lessons.isEmpty) return null;
  JournalLesson? lastStarted;
  for (final lesson in lessons) {
    if (!isAfterDushanbeToday(lesson.date)) lastStarted = lesson;
  }
  return lastStarted ?? lessons.first;
}
