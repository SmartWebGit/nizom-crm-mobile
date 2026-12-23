import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_month_lessons.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_recent_lesson_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "My lessons" of the group screen for a student: every past lesson of the chosen month with the
/// topic, the homework and the student's own mark and grade, from the group's journal (the same
/// month grid the rating reads). Opens on the latest month with lessons; a switch shows the
/// earlier ones.
class StudentGroupLessons extends ConsumerStatefulWidget {
  const StudentGroupLessons({super.key, required this.groupId});

  final int groupId;

  @override
  ConsumerState<StudentGroupLessons> createState() =>
      _StudentGroupLessonsState();
}

class _StudentGroupLessonsState extends ConsumerState<StudentGroupLessons> {
  JournalMonth? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = dushanbeNow();
    final current = JournalMonth.currentInDushanbe();
    final monthsValue = ref.watch(journalMonthsProvider(widget.groupId));
    // The month to open is the latest with lessons: wait for the list rather than load this month
    // first. Without the list (an error) this month opens.
    if (monthsValue.isLoading && !monthsValue.hasValue) {
      return const SkeletonTileList(itemCount: 2, avatar: false);
    }
    final months = recentPastMonths(
      monthsValue.value ?? const <JournalMonth>[],
      current,
    );
    final month = _picked ?? (months.isEmpty ? current : months.last);
    final key = (groupId: widget.groupId, period: month);
    final selfId = ref.watch(selfStudentIdProvider);
    final lessons = ref
        .watch(journalGridProvider(key))
        .whenData(
          (grid) => selfId == null
              ? const <StudentRecentLesson>[]
              : studentMonthLessons(
                  grid,
                  groupId: widget.groupId,
                  studentId: selfId,
                ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (months.length > 1) ...[
          AppSegmented<JournalMonth>(
            segments: [
              for (final item in months)
                AppSegment(
                  value: item,
                  label: formatMonthTab(l10n, item.month),
                ),
            ],
            selected: month,
            onChanged: (item) => setState(() => _picked = item),
          ),
          const SizedBox(height: AppSpacing.s3),
        ],
        AsyncBlock<List<StudentRecentLesson>>(
          value: lessons,
          onRetry: () => ref.invalidate(journalGridProvider(key)),
          isEmpty: (list) => list.isEmpty,
          emptyMessage: l10n.studentNoPastLessons,
          emptyIcon: LucideIcons.bookOpen,
          loading: const SkeletonTileList(itemCount: 2, avatar: false),
          data: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, lesson) in list.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.s1h),
                StudentRecentLessonRow(lesson: lesson, now: now, inGroup: true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
