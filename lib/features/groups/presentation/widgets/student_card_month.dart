import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_lesson_history.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The month of a student's card: "Numbers" with a switch of this and the last month, three tiles
/// (attendance, average grade, absences) and the history of the lessons.
class StudentCardMonth extends ConsumerStatefulWidget {
  const StudentCardMonth({
    super.key,
    required this.groupId,
    required this.studentId,
  });

  final int groupId;
  final int studentId;

  @override
  ConsumerState<StudentCardMonth> createState() => _StudentCardMonthState();
}

class _StudentCardMonthState extends ConsumerState<StudentCardMonth> {
  /// `0`: this month, `1`: the one before.
  int _back = 0;

  static JournalMonth _monthBack(int back) {
    final now = JournalMonth.currentInDushanbe();
    final date = DateTime(now.year, now.month - back);
    return JournalMonth(date.year, date.month);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final month = _monthBack(_back);
    final key = (groupId: widget.groupId, month: month);
    final grid = ref.watch(journalGridProvider(key));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.studentCardNumbers,
                style: theme.textTheme.labelMedium,
              ),
            ),
            Expanded(
              child: AppSegmented<int>(
                selected: _back,
                onChanged: (value) => setState(() => _back = value),
                segments: [
                  for (final back in const [1, 0])
                    AppSegment(
                      value: back,
                      label: formatMonthShort(l10n, _monthBack(back).month),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        grid.when(
          loading: () =>
              const SkeletonGroup(child: SkeletonBox(height: AppSpacing.s6)),
          error: (error, _) => BlockErrorCard(
            message: errorMessage(l10n, error),
            onRetry: () => ref.invalidate(journalGridProvider(key)),
          ),
          data: (data) {
            final stats = data == null
                ? null
                : GroupStudentMonth.of(data)[widget.studentId];
            final percent = stats?.attendancePercent;
            final grade = stats?.averageGrade;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Number(
                        label: l10n.journalEntryAttendance,
                        value: percent == null ? '—' : '$percent%',
                      ),
                      const SizedBox(width: AppSpacing.s1h),
                      _Number(
                        label: l10n.studentCardAverage,
                        value: grade == null ? '—' : formatScore(grade),
                      ),
                      const SizedBox(width: AppSpacing.s1h),
                      _Number(
                        label: l10n.studentCardAbsences,
                        value: stats == null ? '—' : '${stats.absences}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                SectionDivider(
                  label: l10n.studentCardHistory(
                    formatMonthShort(l10n, month.month),
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                StudentLessonHistory(grid: data, studentId: widget.studentId),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A caption over a big number.
class _Number extends StatelessWidget {
  const _Number({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.s2h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(value, style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
