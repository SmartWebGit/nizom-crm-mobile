import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_filter_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_list_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_card.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// "My clusters", a section of the mentor's bottom bar: title, search, the folder tabs "Active /
/// Completed / Inactive" and the cards in the white panel under them. Laid out as "My groups".
/// A made-up card for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonCluster = ClusterGroup.fromJson({
  'name': 'Cluster group name',
  'clusterName': 'Program name',
  'studentCount': 24,
  'subgroupCount': 2,
  'status': 0,
});

class ClusterGroupsScreen extends ConsumerWidget {
  const ClusterGroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(
      clusterGroupsFilterProvider.select((filter) => filter.status),
    );
    final filter = ref.read(clusterGroupsFilterProvider.notifier);
    final page = ref.watch(clusterGroupsListProvider);
    final myGroupIds = ref.watch(myGroupIdsProvider).value;

    FolderTab<GroupStatus> tab(GroupStatus value, String name) {
      // The count is known for the tab on screen only.
      final count = value == status ? page.shownTotal : null;
      return FolderTab(
        value: value,
        label: count == null ? name : '$name · $count',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            AppSpacing.s4,
            AppSpacing.screenH,
            AppSpacing.s3,
          ),
          child: Text(
            l10n.clustersMineTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
          child: SearchField(
            hint: l10n.groupsSearchHint,
            onChanged: filter.setSearch,
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: FolderTabs<GroupStatus>(
              expand: true,
              selected: status,
              onChanged: filter.setStatus,
              tabs: [
                tab(GroupStatus.active, l10n.groupsTabActive),
                tab(GroupStatus.completed, l10n.groupsTabDone),
                tab(GroupStatus.inactive, l10n.groupsTabInactive),
              ],
              child: PagedListView(
                value: page,
                padding: const EdgeInsets.all(AppSpacing.s2),
                separatorHeight: AppSpacing.s1h,
                framedEmpty: false,
                emptyMessage: l10n.clustersEmpty,
                placeholder: _skeletonCluster,
                onRefresh: () {
                  ref.invalidate(myGroupIdsProvider);
                  return ref.refresh(clusterGroupsListProvider.future);
                },
                onLoadMore: () =>
                    ref.read(clusterGroupsListProvider.notifier).loadMore(),
                itemKey: (item) => item.id,
                itemBuilder: (context, cluster) => ClusterGroupCard(
                  cluster: cluster,
                  myGroupIds: myGroupIds,
                  onTap: () => context.push(AppRoutes.clusterGroup(cluster.id)),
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
