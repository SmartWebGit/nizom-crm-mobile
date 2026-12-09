import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_today.dart';
import 'package:nizom_crm_mobile/features/home/presentation/widgets/today_lesson_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One lesson of today: the start time on the left, the group and its room, a badge on the right
/// (marked · 9/10, now, in 1 h 30, not marked). The lesson going on is the "selected" row.
class TodayLessonRow extends StatelessWidget {
  const TodayLessonRow({super.key, required this.lesson, required this.onTap});

  final TodayLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = lesson.details(l10n);

    final badge = switch (lesson.phase) {
      // Marked by hand, or attendance the dashboard does not know: "held" without numbers.
      TodayPhase.marked => StatusBadge(
        label: (lesson.markedCount ?? 0) > 0
            ? l10n.todayBadgeMarked(
                lesson.presentCount ?? 0,
                lesson.markedCount!,
              )
            : l10n.journalLessonHeld,
        tone: AppTone.success,
      ),
      TodayPhase.unmarked => StatusBadge(
        label: l10n.todayBadgeUnmarked,
        tone: AppTone.warning,
      ),
      TodayPhase.now => StatusBadge(
        label: l10n.todayBadgeNow,
        tone: AppTone.info,
        solid: true,
      ),
      TodayPhase.upcoming => StatusBadge(label: lesson.startsIn(l10n)),
    };

    return LessonRow(
      time: lesson.startText,
      title: lesson.groupName,
      subtitle: details.isEmpty ? null : details,
      live: lesson.phase == TodayPhase.now,
      badge: badge,
      onTap: onTap,
    );
  }
}
