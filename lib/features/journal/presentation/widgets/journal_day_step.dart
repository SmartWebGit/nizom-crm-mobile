import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';

/// Where a side button leads: a lesson of this month, or another month or lesson block (its first
/// or [last] lesson).
class JournalDayStep {
  const JournalDayStep.lesson(JournalLesson this.lesson)
    : period = null,
      last = false;

  const JournalDayStep.period(JournalPeriod this.period, {required this.last})
    : lesson = null;

  final JournalLesson? lesson;
  final JournalPeriod? period;
  final bool last;

  String label(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson?.date;
    if (date != null) return formatDayMonthShort(l10n, date);
    return period?.stepLabel(l10n, last: last) ?? '';
  }
}
