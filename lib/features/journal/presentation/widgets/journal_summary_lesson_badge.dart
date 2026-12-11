import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The state of the lesson in the day summary: "Ahead" for a lesson still to come, else "Held" or
/// "Not held". [viewer] (a student) gets no "Not held": that is the staff's bookkeeping, and to a
/// student it reads as "there was no lesson".
class JournalSummaryLessonBadge extends StatelessWidget {
  const JournalSummaryLessonBadge({
    super.key,
    required this.day,
    this.viewer = false,
  });

  final JournalDay day;
  final bool viewer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (day.isInFuture) {
      return StatusBadge(label: l10n.journalLessonAhead, tone: StatusTone.info);
    }
    if (day.status == LessonStatus.held) {
      return StatusBadge(
        label: l10n.journalLessonHeld,
        tone: StatusTone.success,
      );
    }
    return viewer
        ? const SizedBox.shrink()
        : StatusBadge(label: l10n.journalNotHeld, tone: StatusTone.warning);
  }
}
