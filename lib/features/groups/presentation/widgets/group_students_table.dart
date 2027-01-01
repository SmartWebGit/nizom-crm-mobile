import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_selection_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_add_students_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_attendance_text.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_row.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_student_menu.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_table_skeleton.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_line.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_group_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/student_selection_bar.dart';

/// The "Students" tab of the group (DESIGN.md, "Группа"): a row card per student with "in the
/// group since …", this month's attendance and the average grade. Three or more absences in a row
/// turn the row red. The numbers come from the journal's month table. Those who see money also see
/// what the student owes or has paid ([RosterPaymentLine]).
class GroupStudentsTable extends ConsumerWidget {
  const GroupStudentsTable({super.key, required this.groupId});

  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final month = JournalMonth.currentInDushanbe();
    final students = ref.watch(groupStudentsProvider(groupId));
    final grid = ref
        .watch(journalGridProvider((groupId: groupId, period: month)))
        .value;
    final opens = canOpenStudentCard(ref.watch(currentRoleProvider));
    final manages = canChangeGroupMembers(ref);
    final group = ref.watch(groupDetailProvider(groupId)).value;
    final selection = ref.watch(groupSelectionProvider(groupId));
    final adds =
        manages &&
        group != null &&
        !group.isCluster &&
        group.status != GroupStatus.completed;
    // Moving does not depend on the status of the group (the web does not ask either).
    final moves = manages && group != null && !group.isCluster;
    final ticks = ref.read(groupSelectionProvider(groupId).notifier);
    Future<void> transferTicked(List<int> ids) async {
      if (ids.isEmpty) return;
      final moved = await StudentGroupSheet.transferMany(
        context,
        groupId: groupId,
        studentIds: ids,
      );
      if (moved == true) {
        ticks.stop();
      }
    }

    final isReadOnly = ref.watch(isReadOnlyProvider);
    Widget? topBar(List<GroupStudent> list) {
      // Only the ticked ones still in the list count: the list may have changed under the ticks.
      final ticked = selection == null
          ? null
          : {
              for (final s in list)
                if (selection.contains(s.studentId)) s.studentId,
            };
      final showSelect = moves && (selection != null || list.length > 1);
      if (!adds && !showSelect) return null;
      final addButton = AppButton(
        label: l10n.groupAddStudents,
        icon: LucideIcons.userPlus,
        variant: AppButtonVariant.outline,
        size: AppButtonSize.small,
        locked: isReadOnly,
        onPressed: () => GroupAddStudentsSheet.show(context, group),
      );
      final selectBar = StudentSelectionBar(
        selected: ticked,
        locked: isReadOnly,
        onStart: ticks.start,
        onCancel: ticks.stop,
        onSelectAll: () => ticks.setAll([for (final s in list) s.studentId]),
        onTransfer: () => transferTicked([...?ticked]),
      );
      final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;
      if (adds && showSelect && selection == null && !largeText) {
        return Row(
          children: [
            Expanded(flex: 3, child: addButton),
            const SizedBox(width: AppSpacing.s2),
            Expanded(flex: 2, child: selectBar),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (adds && selection == null) addButton,
          if (adds && selection == null && showSelect)
            const SizedBox(height: AppSpacing.s1h),
          if (showSelect) selectBar,
        ],
      );
    }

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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topBar(list) case final bar?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s2,
                    AppSpacing.s2,
                    AppSpacing.s2,
                    0,
                  ),
                  child: bar,
                ),
              EmptyState(
                message: l10n.journalNoStudents,
                icon: LucideIcons.users,
                framed: false,
              ),
            ],
          );
        }
        final theme = Theme.of(context);
        final monthName = formatMonthShort(l10n, month.month);
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topBar(list) case final bar?) ...[
                bar,
                const SizedBox(height: AppSpacing.s2),
              ],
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
                    final ticked = selection?.contains(student.studentId);
                    return GroupMemberRow(
                      leading: ticked == null
                          ? null
                          : Icon(
                              ticked
                                  ? LucideIcons.circleCheck
                                  : LucideIcons.circle,
                            ),
                      selected: ticked ?? false,
                      onLongPress: !manages || ticked != null
                          ? null
                          : () => openGroupStudentMenu(
                              context,
                              ref,
                              groupId: groupId,
                              student: student,
                            ),
                      onTap: ticked != null
                          ? () => ticks.toggle(student.studentId)
                          : !opens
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
                      badge: RosterPaymentLine.shows(student)
                          ? RosterPaymentLine(
                              student: student,
                              group: group?.billingPeriod,
                            )
                          : null,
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
