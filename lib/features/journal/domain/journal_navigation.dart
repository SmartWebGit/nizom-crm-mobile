import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';

/// The period on screen: the user's pick, else the one [shown] before the list was loaded again
/// (the screen does not jump under the person when another block became the current one), else the
/// default one. [periods] are all blocks or all months. A block is looked up again by its id,
/// because it may have changed since (a lesson was added, it got longer); a picked month stays, even
/// one that has just got its first lesson. `null` when the group has no lessons at all.
JournalPeriod? activePeriod(
  List<JournalPeriod> periods, {
  required JournalPeriod? picked,
  JournalPeriod? shown,
  required JournalMonth current,
}) {
  final blocks = periods.whereType<JournalBlock>().toList();
  if (blocks.isEmpty && picked is JournalMonth) return picked;
  for (final wanted in [picked, shown]) {
    for (final period in periods) {
      if (period == wanted) return period;
    }
  }
  if (blocks.isNotEmpty) return pickDefaultBlock(blocks);
  return pickDefaultMonth(periods.whereType<JournalMonth>().toList(), current);
}

/// The block the journal opens on: the one the server calls current, else the last. [blocks] go by
/// date and are not empty.
JournalBlock pickDefaultBlock(List<JournalBlock> blocks) =>
    blocks.firstWhere((block) => block.isCurrent, orElse: () => blocks.last);

/// The period a lesson on [date] is in: with [blocks] the last one that began not later than it (or
/// the first, when it is before them all), as the server puts extra lessons; else its month.
JournalPeriod periodOfDate(List<JournalBlock> blocks, DateTime date) {
  if (blocks.isEmpty) return JournalMonth.of(date);
  return blocks.lastWhere(
    (block) => !block.from.isAfter(date),
    orElse: () => blocks.first,
  );
}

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

/// The lesson with [id], if [lessons] have it.
JournalLesson? lessonById(List<JournalLesson> lessons, int? id) {
  for (final lesson in lessons) {
    if (lesson.id == id) return lesson;
  }
  return null;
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
