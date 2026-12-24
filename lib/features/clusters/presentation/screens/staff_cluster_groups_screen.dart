import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_card.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_pick_select.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// A made-up card for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonCohort = ClusterGroup.fromJson({
  'name': 'Cluster group name',
  'clusterName': 'Program name',
  'studentCount': 24,
  'subgroupCount': 2,
  'status': 0,
});

/// "Cluster groups" of the branch for the staff (from "More"): a search, the cluster to narrow to,
/// the folder tabs by status and the same cards the mentor sees; "+" opens the form of a new one.
/// The cards and the list are the mentor's "My clusters", without the marks of own groups.
class StaffClusterGroupsScreen extends ConsumerWidget {
  const StaffClusterGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final current = ref.watch(clusterGroupsFilterProvider);
    final filter = ref.read(clusterGroupsFilterProvider.notifier);
    final page = ref.watch(clusterGroupsListProvider);

    FolderTab<GroupStatus> tab(GroupStatus value, String name) {
      final count = value == current.status ? page.shownTotal : null;
      return FolderTab(
        value: value,
        label: count == null ? name : '$name · $count',
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.clustersCohortsTitle),
        actions: [
          if (can(role, AppAction.clusterGroupsCreate))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.clustersCohortCreateTitle,
                onPressed: () =>
                    context.push(AppRoutes.cohortCreateFor(current.clusterId)),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s2,
              AppSpacing.screenH,
              0,
            ),
            child: SearchField(
              hint: l10n.groupsSearchHint,
              onChanged: filter.setSearch,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.s2,
              AppSpacing.screenH,
              0,
            ),
            child: ClusterPickSelect(
              value: current.clusterId,
              clearLabel: l10n.clustersFilterAll,
              onChanged: filter.setCluster,
            ),
          ),
          const SizedBox(height: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: FolderTabs<GroupStatus>(
                expand: true,
                selected: current.status,
                onChanged: filter.setStatus,
                tabs: [
                  tab(GroupStatus.active, l10n.groupsTabActive),
                  tab(GroupStatus.inactive, l10n.groupsTabInactive),
                  tab(GroupStatus.completed, l10n.groupsTabDone),
                ],
                child: PagedListView<ClusterGroup>(
                  value: page,
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  separatorHeight: AppSpacing.s1h,
                  framedEmpty: false,
                  emptyMessage: l10n.clustersEmpty,
                  placeholder: _skeletonCohort,
                  onRefresh: () =>
                      ref.refresh(clusterGroupsListProvider.future),
                  onLoadMore: () =>
                      ref.read(clusterGroupsListProvider.notifier).loadMore(),
                  itemKey: (item) => item.id,
                  itemBuilder: (context, cohort) => ClusterGroupCard(
                    cluster: cohort,
                    onTap: () => context.push(AppRoutes.cohort(cohort.id)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ),
    );
  }
}
