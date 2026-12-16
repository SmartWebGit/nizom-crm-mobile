import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_groups_filter_provider.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The list of cluster groups: reloads from page 1 whenever the filter or the center changes.
class ClusterGroupsListNotifier extends PagedNotifier<ClusterGroup> {
  @override
  Future<PagedState<ClusterGroup>> build() {
    ref.watch(clusterGroupsFilterProvider);
    ref.watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<ClusterGroup>> fetchPage(
    int pageNumber,
    int pageSize,
  ) {
    final filter = ref.read(clusterGroupsFilterProvider);
    return ref
        .read(clusterGroupsRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          name: filter.search,
          status: filter.status,
          clusterId: filter.clusterId,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final clusterGroupsListProvider =
    AsyncNotifierProvider.autoDispose<
      ClusterGroupsListNotifier,
      PagedState<ClusterGroup>
    >(ClusterGroupsListNotifier.new);
