import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Upcoming lessons" of the group card (DESIGN.md, "Группа"): the next three lessons of this month
/// from the journal, today's one "selected", an exam or a test marked with a badge. A failed load
/// says so in one line; the rest of the screen stays.
class GroupUpcomingLessons extends ConsumerWidget {
  const GroupUpcomingLessons({super.key, required this.group});

  final Group group;

  static const int _count = 3;

  /// Today's lesson and the ones after it, in date order.
  static List<JournalLesson> upcoming(List<JournalLesson> lessons) => [
    for (final lesson in lessons)
      if (lesson.date != null && !isBeforeDushanbeToday(lesson.date)) lesson,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = JournalMonth.currentInDushanbe();
    final lessons = ref.watch(
      journalLessonsProvider((groupId: group.id, month: month)),
    );

    return lessons.when(
      skipLoadingOnReload: true,
      loading: () => const Column(
        children: [
          SkeletonBox(height: AppSizes.row),
          SizedBox(height: AppSpacing.s1h),
          SkeletonBox(height: AppSizes.row),
        ],
      ),
      error: (_, _) => Text(
        l10n.groupNoUpcomingLessons,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      data: (list) {
        final next = upcoming(list).take(_count).toList();
        if (next.isEmpty) {
          return Text(
            l10n.groupNoUpcomingLessons,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, lesson) in next.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpacing.s1h),
              _LessonRow(group: group, lesson: lesson),
            ],
          ],
        );
      },
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.group, required this.lesson});

  final Group group;
  final JournalLesson lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = lesson.date!;
    final today = isDushanbeToday(date);
    final weekday = lesson.weekday?.shortLabel(l10n);
    final title = [?weekday, formatDayMonthShort(l10n, date)].join(', ');

    return AppTile(
      title: title,
      subtitle: group.lessonStartTime.isEmpty ? null : group.timeRange,
      state: today ? TileState.selected : TileState.normal,
      trailing: today
          ? StatusBadge(label: l10n.dateToday, tone: StatusTone.info)
          : lesson.type == LessonType.regular
          ? null
          : StatusBadge(
              label: lesson.type.label(l10n),
              tone: StatusTone.warning,
            ),
    );
  }
}
