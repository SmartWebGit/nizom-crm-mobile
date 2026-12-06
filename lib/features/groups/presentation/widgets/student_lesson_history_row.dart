import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_style.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One lesson of the student's history: the day, the attendance in its color, the grade and the
/// comment.
class StudentLessonHistoryRow extends StatelessWidget {
  const StudentLessonHistoryRow({
    super.key,
    required this.lesson,
    required this.cell,
  });

  final JournalLesson lesson;
  final JournalCell cell;

  static const double _dateWidth = 96;
  static const double _square = 28;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final muted = theme.colorScheme.onSurfaceVariant;
    final status = cell.attendance;
    final style = status == null
        ? null
        : JournalStatusStyle.of(context, status);
    final grade = cell.grade;
    final comment = cell.comment;
    final weekday = lesson.weekday?.shortLabel(l10n);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2h,
        vertical: AppSpacing.s2,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _dateWidth,
            child: Text(
              [?weekday, formatDayMonthShort(l10n, lesson.date!)].join(', '),
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
          ),
          Container(
            width: _square,
            height: _square,
            decoration: BoxDecoration(
              color: style?.fill ?? colors.secondaryFill,
              borderRadius: AppRadius.smBorder,
            ),
            child: Icon(
              style?.icon ?? LucideIcons.minus,
              size: 16,
              color: style?.text ?? muted,
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.s1h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      status?.label(l10n) ?? l10n.journalNotMarked,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (lesson.type == LessonType.exam)
                      const JournalTypeBadge(
                        type: LessonType.exam,
                        short: true,
                      ),
                  ],
                ),
                if (comment != null)
                  Text(
                    comment,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          StatusBadge(
            label: grade == null ? '—' : formatScore(grade),
            tone: grade == null ? AppTone.neutral : AppTone.info,
          ),
        ],
      ),
    );
  }
}
