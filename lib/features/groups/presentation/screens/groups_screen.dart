import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_card_stats_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/groups_sort_provider.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_card.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/groups_filters_bar.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/groups_header.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/student_groups_list.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up card for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonGroup = Group.fromJson({
  'name': 'English Intermediate B1',
  'mentor': {'fullName': 'Mentor Full Name'},
  'courseName': 'English language',
  'lessonDays': '1,3,5',
  'lessonStartTime': '14:00:00',
  'lessonEndTime': '15:30:00',
  'currentStudentsCount': 12,
  'status': 0,
});

/// "My groups" (DESIGN.md): title and order, search, the folder tabs "Active / Completed /
/// Inactive" and the cards in the white panel under them. The list loads page by page.
/// A student gets [StudentGroupsList] instead.
class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A student's own few groups: one list, without tabs and search.
    if (seesGroupAsMember(ref.watch(currentRoleProvider))) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GroupsHeader(),
          Expanded(child: StudentGroupsList(placeholder: _skeletonGroup)),
        ],
      );
    }

    final l10n = context.l10n;
    final status = ref.watch(
      groupsFilterProvider.select((filter) => filter.status),
    );
    final page = ref.watch(groupsListProvider);
    final isMentor = ref.watch(currentRoleProvider) == Role.mentor;
    final sort = ref.watch(groupsSortProvider);
    final loaded = page.value;

    // A mentor's own list, whole on the phone, can be put in order; a part of a long list cannot.
    final shown = !isMentor || loaded == null || loaded.hasNextPage
        ? page
        : page.whenData(
            (state) => state.copyWith(
              items: sortGroups(
                state.items,
                sort,
                clock: dushanbeNow(),
                attendance: sort != GroupsSort.lowAttendance
                    ? const {}
                    : {
                        for (final group in state.items)
                          group.id: ?ref
                              .watch(groupCardStatsProvider(group.id))
                              .value
                              ?.attendancePercent,
                      },
              ),
            ),
          );

    String tab(GroupStatus value, String name) {
      // The count is known for the tab on screen only.
      final count = value == status ? page.shownTotal : null;
      return count == null ? name : '$name · $count';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const GroupsHeader(),
        const GroupsFiltersBar(),
        const SizedBox(height: AppSpacing.s3),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: FolderTabs<GroupStatus>(
              expand: true,
              selected: status ?? GroupStatus.active,
              onChanged: ref.read(groupsFilterProvider.notifier).setStatus,
              tabs: [
                FolderTab(
                  value: GroupStatus.active,
                  label: tab(GroupStatus.active, l10n.groupsTabActive),
                ),
                FolderTab(
                  value: GroupStatus.completed,
                  label: tab(GroupStatus.completed, l10n.groupsTabDone),
                ),
                FolderTab(
                  value: GroupStatus.inactive,
                  label: tab(GroupStatus.inactive, l10n.groupsTabInactive),
                ),
              ],
              child: PagedListView(
                value: shown,
                padding: const EdgeInsets.all(AppSpacing.s2),
                separatorHeight: AppSpacing.s1h,
                framedEmpty: false,
                emptyMessage: l10n.groupsEmpty,
                placeholder: _skeletonGroup,
                onRefresh: () {
                  ref.invalidate(groupCardStatsProvider);
                  return ref.refresh(groupsListProvider.future);
                },
                onLoadMore: () =>
                    ref.read(groupsListProvider.notifier).loadMore(),
                itemKey: (item) => item.id,
                itemBuilder: (context, group) => Consumer(
                  builder: (context, ref, _) => GroupCard(
                    group: group,
                    showMentor: !isMentor,
                    // Only a mentor's cards ask the journal: staff have long lists.
                    // The skeleton card asks nothing from the server.
                    stats:
                        isMentor &&
                            group.status == GroupStatus.active &&
                            !identical(group, _skeletonGroup)
                        ? ref.watch(groupCardStatsProvider(group.id)).value
                        : null,
                    onTap: () =>
                        context.push('${AppRoutes.groups}/${group.id}'),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
      ],
    );
  }
}
