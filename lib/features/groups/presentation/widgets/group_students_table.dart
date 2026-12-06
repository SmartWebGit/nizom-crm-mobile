import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_attendance_text.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_skeleton.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The "Students" tab of the group (DESIGN.md, "Группа"): a row card per student with "in the
/// group since …", this month's attendance and the average grade. Three or more absences in a row
/// turn the row red. The numbers come from the journal's month table.
class GroupStudentsTable extends ConsumerWidget {
  const GroupStudentsTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = JournalMonth.currentInDushanbe();
    final students = ref.watch(groupStudentsProvider(groupId));
    final grid = ref
        .watch(journalGridProvider((groupId: groupId, month: month)))
        .valueOrNull;
    final opens = canOpenStudentCard(ref.watch(currentRoleProvider));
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
          return EmptyState(
            message: l10n.journalNoStudents,
            icon: LucideIcons.users,
            framed: false,
          );
        }
        final theme = Theme.of(context);
        final monthName = formatMonthShort(l10n, month.month);
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GroupTableHeader(
                first: l10n.groupColStudent,
                columns: [
                  '${l10n.groupColAttendance}\n$monthName',
                  '${l10n.groupColGrade}\n$monthName',
                ],
              ),
              for (final (index, student) in list.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.s1h),
                Builder(
                  builder: (context) {
                    final month = stats[student.studentId];
                    final grade = month?.averageGrade;
                    final joined = student.joinDate;
                    final alert = month?.isAbsentTooLong ?? false;
                    return GroupMemberRow(
                      onTap: !opens
                          ? null
                          : () => context.push(
                              AppRoutes.groupStudent(
                                groupId,
                                student.studentId,
                              ),
                            ),
                      id: student.studentId,
                      name: student.fullName,
                      imageUrl: student.imageUrl,
                      alert: alert,
                      caption: alert
                          ? l10n.groupAbsentStreak(month!.absentStreak)
                          : joined == null
                          ? null
                          : l10n.groupInGroupSince(formatDate(joined)),
                      columns: [
                        GroupAttendanceText(month?.attendancePercent),
                        if (grade == null)
                          Text(
                            '—',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          )
                        else
                          StatusBadge(label: formatScore(grade)),
                      ],
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
