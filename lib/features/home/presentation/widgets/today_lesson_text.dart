import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Texts of a lesson of today, in one place for the hero card and the rows.
extension TodayLessonText on TodayLesson {
  /// `14:00`.
  String get startText => formatTime(start);

  /// `14:00–15:30`.
  String get rangeText => '${formatTime(start)}–${formatTime(end)}';

  /// "Замена за Каримов Ш. · Каб. 3 · 14 уч." without the parts the API did not send.
  String details(AppLocalizations l10n) => [
    if (substituteFor != null)
      l10n.todaySubstitutionFor(substituteFor!)
    else if (isUnplanned)
      l10n.journalLessonUnplanned,
    ?classroom,
    if (studentCount != null) l10n.todayStudentsShort(studentCount!),
  ].join(' · ');

  /// "через 40 мин" / "через 1 ч 30 мин".
  String startsIn(AppLocalizations l10n) {
    final minutes = minutesToStart;
    if (minutes < 60) return l10n.todayStartsIn(minutes);
    return l10n.todayStartsInHours(minutes ~/ 60, minutes % 60);
  }
}
