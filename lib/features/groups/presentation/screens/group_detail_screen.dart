import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_expired_notice.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_form.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_students_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_course_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_detail_skeleton.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_form_sheet.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_member_blocks.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_members_tabs.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_more_button.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';

/// The group (DESIGN.md, "Группа"): the back tile and the status badge on top; the name with
/// "course · room · students"; the course card (progress, upcoming lessons, the journal button);
/// the folder tabs "Students / Rating / Left". Opened inside the shell, under the bottom bar.
///
/// A student sees the group as a member ([seesGroupAsMember]): instead of the tabs,
/// [GroupMemberBlocks]. The branch's admin and manager edit a course group from the pencil on
/// top and take its steps (start, extend, finish…) from the "⋯"; a cluster subgroup is edited in
/// its cluster, on the web.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final int groupId;

  /// Pull to refresh: the group, its students, the journal numbers the tables use and whether the
  /// cluster subgroup has lessons ahead.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(groupStudentsProvider(groupId));
    ref.invalidate(groupLeftStudentsProvider(groupId));
    ref.invalidate(journalLessonsProvider);
    ref.invalidate(journalGridProvider);
    ref.invalidate(journalMonthsProvider(groupId));
    ref.invalidate(journalBlocksProvider(groupId));
    ref.invalidate(subgroupScheduleProvider);
    final _ = await ref.refresh(groupDetailProvider(groupId).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupDetailProvider(groupId));
    final status = group.value?.status;
    final role = ref.watch(currentRoleProvider);
    final member = seesGroupAsMember(role);
    final loaded = group.value;
    final editable =
        loaded != null && !loaded.isCluster && canManageGroups(role);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        actions: [
          if (editable)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.s2),
              child: AppIconButton(
                icon: LucideIcons.pencil,
                tooltip: context.l10n.groupEditTitle,
                onPressed: () => GroupFormSheet.edit(context, loaded),
              ),
            ),
          if (editable)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.s2),
              child: GroupMoreButton(group: loaded),
            ),
          if (status != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: Center(
                child: GroupStatusBadge(status: status, member: member),
              ),
            ),
        ],
      ),
      body: AppRefresh(
        onRefresh: () => _refresh(ref),
        child: AsyncValueView(
          value: group,
          onRetry: () => ref.invalidate(groupDetailProvider(groupId)),
          loading: const GroupDetailSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              GroupHeader(group: data),
              const SizedBox(height: AppSpacing.s4),
              if (data.clusterGroupId case final cohortId?)
                SubgroupExpiredNotice(
                  cohortId: cohortId,
                  subgroupId: data.id,
                  name: data.name,
                ),
              GroupCourseCard(group: data),
              const SizedBox(height: AppSpacing.s4),
              if (member)
                GroupMemberBlocks(group: data)
              else
                GroupMembersTabs(groupId: data.id),
            ],
          ),
        ),
      ),
    );
  }
}
