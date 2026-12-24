import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_form_sheet.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_list_row.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/widgets/course_months_chip.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/folder_tabs.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

/// A made-up row for the first-load skeleton: only the shape of its texts is drawn.
final _skeletonCluster = Cluster.fromJson(const {
  'name': 'Cluster name',
  'durationInMonth': 10,
  'price': 1000,
  'status': 0,
});

/// "Clusters" of the branch (from "More"): the programs the cluster groups study by. A search, the
/// length, the folder tabs by status and a row per cluster; "+" adds one, a row opens its card.
class ClustersScreen extends ConsumerWidget {
  const ClustersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = ref.watch(currentRoleProvider);
    final status = ref.watch(
      clustersFilterProvider.select((filter) => filter.status),
    );
    final filter = ref.read(clustersFilterProvider.notifier);
    final page = ref.watch(clustersListProvider);

    FolderTab<GroupStatus> tab(GroupStatus value, String name) {
      // The count is known for the tab on screen only.
      final count = value == status ? page.shownTotal : null;
      return FolderTab(
        value: value,
        label: count == null ? name : '$name · $count',
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.clustersCatalogTitle),
        actions: [
          if (can(role, AppAction.clustersCreate))
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: AppIconButton(
                icon: LucideIcons.plus,
                tooltip: l10n.clustersCreateTitle,
                onPressed: () => ClusterFormSheet.create(context),
              ),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s2),
          AppFilterBar(
            searchHint: l10n.clustersCatalogSearch,
            onSearch: filter.setSearch,
            chips: [
              CourseMonthsChip(
                value: ref.watch(
                  clustersFilterProvider.select((filter) => filter.months),
                ),
                onChanged: filter.setMonths,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
              ),
              child: FolderTabs<GroupStatus>(
                expand: true,
                selected: status,
                onChanged: filter.setStatus,
                tabs: [
                  tab(GroupStatus.active, l10n.groupsTabActive),
                  tab(GroupStatus.inactive, l10n.groupsTabInactive),
                  tab(GroupStatus.completed, l10n.groupsTabDone),
                ],
                child: PagedListView<Cluster>(
                  value: page,
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  separatorHeight: AppSpacing.s1h,
                  framedEmpty: false,
                  emptyMessage: l10n.clustersCatalogEmpty,
                  placeholder: _skeletonCluster,
                  onRefresh: () => ref.refresh(clustersListProvider.future),
                  onLoadMore: () =>
                      ref.read(clustersListProvider.notifier).loadMore(),
                  itemKey: (item) => item.id,
                  itemBuilder: (context, cluster) => ClusterListRow(
                    cluster: cluster,
                    skeleton: identical(cluster, _skeletonCluster),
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
