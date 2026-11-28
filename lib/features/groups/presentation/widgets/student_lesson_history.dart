import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_style.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_type_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The lessons of the month that have taken place, the newest first: the date, the attendance as an
/// icon and a word, the comment of the cell and the grade.
class StudentLessonHistory extends StatelessWidget {
  const StudentLessonHistory({
    super.key,
    required this.grid,
    required this.studentId,
  });

  /// `null`: a month without lessons.
  final JournalMonthGrid? grid;
  final int studentId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = grid;
    JournalGridStudent? student;
    for (final row in data?.students ?? const <JournalGridStudent>[]) {
      if (row.studentId == studentId) student = row;
    }
    final lessons = [
      for (final lesson in data?.lessons ?? const <JournalLesson>[])
        if (lesson.date != null &&
            !lesson.isInFuture &&
            student?.cells[lesson.id] != null)
          lesson,
    ]..sort((a, b) => b.date!.compareTo(a.date!));

    if (lessons.isEmpty) {
      return BlockEmptyCard(
        message: l10n.journalNoLessons,
        icon: Icons.event_busy_outlined,
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, lesson) in lessons.indexed) ...[
            if (index > 0)
              Divider(
                height: AppSizes.border,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            _HistoryRow(lesson: lesson, cell: student!.cells[lesson.id]!),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.lesson, required this.cell});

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
              style?.icon ?? Icons.remove_rounded,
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
