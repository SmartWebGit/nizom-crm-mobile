import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

import 'group_member_row.dart';
import 'group_table_header.dart';
import 'group_table_skeleton.dart';

/// The "Students" tab of the group (DESIGN.md, "Группа"): STUDENT / ATTEND. / GRADE, a row per
/// student with the avatar, "in the group since …", this month's attendance in percent and the
/// average grade as a badge. The numbers come from the journal's month table; a student with
/// nothing marked yet shows a dash.
class GroupStudentsTable extends ConsumerWidget {
  const GroupStudentsTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final students = ref.watch(groupStudentsProvider(groupId));
    final grid = ref
        .watch(
          journalGridProvider((
            groupId: groupId,
            month: JournalMonth.currentInDushanbe(),
          )),
        )
        .valueOrNull;
    final stats = grid == null
        ? const <int, GroupStudentMonth>{}
        : GroupStudentMonth.of(grid);

    return students.when(
      skipLoadingOnReload: true,
      loading: () => const GroupTableSkeleton(),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: BlockErrorCard(
          message: errorMessage(l10n, error),
          onRetry: () => ref.invalidate(groupStudentsProvider(groupId)),
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.s3),
            child: BlockEmptyCard(
              message: l10n.journalNoStudents,
              icon: Icons.groups_outlined,
            ),
          );
        }
        final theme = Theme.of(context);
        final dash = Text(
          '—',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GroupTableHeader(
              first: l10n.groupColStudent,
              columns: [l10n.groupColAttendance, l10n.groupColGrade],
            ),
            for (final (index, student) in list.indexed) ...[
              if (index > 0) const Divider(height: 1),
              Builder(
                builder: (context) {
                  final month = stats[student.studentId];
                  final percent = month?.attendancePercent;
                  final grade = month?.averageGrade;
                  final joined = student.joinDate;
                  return GroupMemberRow(
                    id: student.studentId,
                    name: student.fullName,
                    imageUrl: student.imageUrl,
                    caption: joined == null
                        ? null
                        : l10n.groupInGroupSince(formatDate(joined)),
                    columns: [
                      if (percent == null)
                        dash
                      else
                        Text(
                          '$percent%',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      if (grade == null)
                        dash
                      else
                        StatusBadge(
                          label: formatScore(grade),
                          tone: StatusTone.info,
                        ),
                    ],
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
