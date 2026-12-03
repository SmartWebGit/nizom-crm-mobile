import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// Where a side button leads: a lesson of this month, or another month (its first or [last]
/// lesson).
class JournalDayStep {
  const JournalDayStep.lesson(JournalLesson this.lesson)
    : month = null,
      last = false;

  const JournalDayStep.month(JournalMonth this.month, {required this.last})
    : lesson = null;

  final JournalLesson? lesson;
  final JournalMonth? month;
  final bool last;

  String label(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson?.date;
    if (date != null) return formatDayMonthShort(l10n, date);
    final target = month;
    return target == null ? '' : formatMonthShort(l10n, target.month);
  }
}
