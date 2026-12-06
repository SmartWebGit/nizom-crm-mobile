import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Ahead" for a lesson still to come, else "Held" or "Not held".
/// The state of the lesson in the day summary: ahead, held or not held yet.
class JournalSummaryLessonBadge extends StatelessWidget {
  const JournalSummaryLessonBadge({super.key, required this.day});

  final JournalDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (day.isInFuture) {
      return StatusBadge(label: l10n.journalLessonAhead, tone: StatusTone.info);
    }
    return day.status == LessonStatus.held
        ? StatusBadge(label: l10n.journalLessonHeld, tone: StatusTone.success)
        : StatusBadge(label: l10n.journalNotHeld, tone: StatusTone.warning);
  }
}
