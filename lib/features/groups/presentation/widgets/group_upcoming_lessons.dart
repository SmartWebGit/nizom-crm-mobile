import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_lesson_line.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Upcoming lessons" of the group card (DESIGN.md, "Группа"): the next lessons of this month from
/// the journal as compact lines. A failed load says so in one line; the rest of the screen stays.
class GroupUpcomingLessons extends ConsumerWidget {
  const GroupUpcomingLessons({super.key, required this.group, this.now});

  final Group group;

  /// Dushanbe wall clock; tests pass a fixed one.
  final DateTime? now;

  static const int _count = 4;

  /// Today's lesson and the ones after it, in date order.
  static List<JournalLesson> upcoming(List<JournalLesson> lessons) => [
    for (final lesson in lessons)
      if (lesson.date != null && !isBeforeDushanbeToday(lesson.date)) lesson,
  ];

  /// Whether the group's lesson hours cover this minute.
  bool _goingOn(DateTime clock) {
    final start = parseTime(group.lessonStartTime);
    final end = parseTime(group.lessonEndTime);
    if (start == null || end == null) return false;
    final minutes = clock.hour * 60 + clock.minute;
    return minutes >= start.hour * 60 + start.minute &&
        minutes < end.hour * 60 + end.minute;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = JournalMonth.currentInDushanbe();
    final lessons = ref.watch(
      journalLessonsProvider((groupId: group.id, period: month)),
    );
    final none = Text(
      l10n.groupNoUpcomingLessons,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );

    return lessons.when(
      skipLoadingOnReload: true,
      loading: () => const Column(
        children: [
          SkeletonBox(height: AppSpacing.s6),
          SizedBox(height: AppSpacing.s1),
          SkeletonBox(height: AppSpacing.s6),
        ],
      ),
      error: (_, _) => none,
      data: (list) {
        final next = upcoming(list).take(_count).toList();
        if (next.isEmpty) return none;
        final clock = now ?? dushanbeNow();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, lesson) in next.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpacing.s1),
              Builder(
                builder: (context) {
                  final date = lesson.date!;
                  final today = isDushanbeToday(date);
                  final special = lesson.type != LessonType.regular;
                  return GroupLessonLine(
                    today: today,
                    special: special,
                    day: today
                        ? l10n.dateToday
                        : [
                            ?lesson.weekday?.shortLabel(l10n),
                            formatDayMonthShort(l10n, date),
                          ].join(', '),
                    time: group.lessonStartTime.isEmpty ? '' : group.timeRange,
                    note: special
                        ? lesson.type.label(l10n)
                        : today && _goingOn(clock)
                        ? l10n.todayBadgeNow.toLowerCase()
                        : null,
                  );
                },
              ),
            ],
          ],
        );
      },
    );
  }
}
