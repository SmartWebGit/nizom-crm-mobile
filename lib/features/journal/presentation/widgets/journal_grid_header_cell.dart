import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_metrics.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';

/// The head of a lesson column: the weekday (or "ЭКЗ" for an exam) over the date. An amber dot says
/// a past lesson is not marked as held (staff only: [showNotHeld]); today is tinted and a lesson
/// that has not begun is dimmed. A tap opens that lesson as a day.
class JournalGridHeaderCell extends StatelessWidget {
  const JournalGridHeaderCell({
    super.key,
    required this.lesson,
    required this.onTap,
    this.showNotHeld = true,
  });

  final JournalLesson lesson;
  final VoidCallback onTap;

  /// `false` for a student: "not held" is the staff's bookkeeping (it pays the mentor) and to a
  /// student reads as "there was no lesson".
  final bool showNotHeld;

  static const double _dot = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final l10n = context.l10n;

    final weekday = lesson.weekday?.shortLabel(l10n) ?? '';
    final day = lesson.date?.day.toString() ?? '';
    final exam = lesson.type == LessonType.exam;
    final today = isDushanbeToday(lesson.date);
    final muted = lesson.isInFuture;
    final pending =
        showNotHeld &&
        lesson.status != LessonStatus.held &&
        isBeforeDushanbeToday(lesson.date);

    final labelColor = today ? colors.primaryText : scheme.onSurfaceVariant;
    final dayColor = today
        ? colors.primaryText
        : (muted ? scheme.onSurfaceVariant : scheme.onSurface);

    return Semantics(
      button: true,
      label: [
        '$weekday $day',
        if (exam) l10n.lessonTypeExam,
        if (pending) l10n.journalNotHeld,
        if (lesson.status == LessonStatus.held) l10n.journalLessonHeld,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: today ? colors.primarySoft : Colors.transparent,
        child: InkWell(
          enableFeedback: false,
          onTap: onTap,
          child: SizedBox(
            width: exam
                ? JournalGridMetrics.examWidth
                : JournalGridMetrics.cellWidth,
            height: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (exam)
                      const JournalTypeBadge(type: LessonType.exam, short: true)
                    else
                      Text(
                        weekday,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: labelColor,
                          letterSpacing: 0,
                        ),
                      ),
                    Text(
                      day,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: dayColor,
                      ),
                    ),
                  ],
                ),
                if (pending)
                  Positioned(
                    top: AppSpacing.s1,
                    right: AppSpacing.s1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.warningFill,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: _dot),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
