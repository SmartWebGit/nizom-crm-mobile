import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A lesson day as the student reads it: "Today", "Tomorrow", else "Wed, 25 Nov". [now] is the
/// Dushanbe wall clock.
String studentDayLabel(AppLocalizations l10n, DateTime date, DateTime now) {
  final day = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return l10n.dateToday;
  if (diff == 1) return l10n.dateTomorrow;
  return formatLessonDay(l10n, day, Weekday.fromNumber(day.weekday)) ??
      formatDate(day);
}

/// `11:00–13:00`, `11:00`, or `null` when the group has no time.
String? lessonTimeRange(String? start, String? end) {
  if (parseTime(start) == null) return null;
  if (parseTime(end) == null) return formatTime(start);
  return '${formatTime(start)}–${formatTime(end)}';
}
