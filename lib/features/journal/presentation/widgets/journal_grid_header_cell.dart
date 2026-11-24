import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_status.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';

import 'journal_grid_metrics.dart';

/// The head of a lesson column: the weekday over the date. A check mark says the lesson has been
/// held, a cap marks an exam (its grades go up to 100, the others to 10), today is tinted and a
/// lesson that has not begun is dimmed. A tap opens that lesson as a day.
class JournalGridHeaderCell extends StatelessWidget {
  const JournalGridHeaderCell({
    super.key,
    required this.lesson,
    required this.onTap,
  });

  final JournalLesson lesson;
  final VoidCallback onTap;

  bool get _isToday =>
      lesson.date != null &&
      !isBeforeDushanbeToday(lesson.date) &&
      !isAfterDushanbeToday(lesson.date);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final l10n = context.l10n;

    final weekday = lesson.weekday?.shortLabel(l10n) ?? '';
    final day = lesson.date?.day.toString() ?? '';
    final held = lesson.status == LessonStatus.held;
    final exam = lesson.type == LessonType.exam;
    final today = _isToday;
    final muted = lesson.isInFuture;

    final labelColor = today ? colors.primaryText : scheme.onSurfaceVariant;
    final dayColor = today
        ? colors.primaryText
        : (muted ? scheme.onSurfaceVariant : scheme.onSurface);

    return Semantics(
      button: true,
      label: [
        '$weekday $day',
        if (exam) l10n.lessonTypeExam,
        if (held) l10n.journalLessonHeld,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: today ? colors.primarySoft : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: JournalGridMetrics.cellWidth,
            height: JournalGridMetrics.headerHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      weekday,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: labelColor,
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
                if (exam)
                  Positioned(
                    top: AppSpacing.s1,
                    left: AppSpacing.s1,
                    child: Icon(
                      Icons.school_outlined,
                      size: 14,
                      color: colors.primaryText,
                    ),
                  ),
                if (held)
                  Positioned(
                    top: AppSpacing.s1,
                    right: AppSpacing.s1,
                    child: Icon(
                      Icons.check_circle,
                      size: 14,
                      color: colors.successText,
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
