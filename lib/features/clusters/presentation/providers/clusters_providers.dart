import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/features/clusters/data/cluster_groups_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/data/clusters_repository.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/named_item.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// The search, the length and the folder tab above the clusters: active first.
class ClustersFilter {
  const ClustersFilter({
    this.search = '',
    this.status = GroupStatus.active,
    this.months,
  });

  final String search;
  final GroupStatus status;

  /// The length in whole months; `null` is any.
  final int? months;
}

class ClustersFilterController extends Notifier<ClustersFilter> {
  @override
  ClustersFilter build() => const ClustersFilter();

  void setSearch(String value) => state = ClustersFilter(
    search: value.trim(),
    status: state.status,
    months: state.months,
  );

  void setStatus(GroupStatus value) => state = ClustersFilter(
    search: state.search,
    status: value,
    months: state.months,
  );

  void setMonths(int? value) => state = ClustersFilter(
    search: state.search,
    status: state.status,
    months: value,
  );
}

final clustersFilterProvider =
    NotifierProvider.autoDispose<ClustersFilterController, ClustersFilter>(
      ClustersFilterController.new,
    );

/// The branch's clusters page by page; from page 1 again when the filter or the branch changes.
class ClustersListNotifier extends PagedNotifier<Cluster> {
  @override
  Future<PagedState<Cluster>> build() {
    ref
      ..watch(clustersFilterProvider)
      ..watch(centerIdFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<Cluster>> fetchPage(int pageNumber, int pageSize) {
    final filter = ref.read(clustersFilterProvider);
    return ref
        .read(clustersRepositoryProvider)
        .getPage(
          pageNumber: pageNumber,
          pageSize: pageSize,
          search: filter.search,
          status: filter.status,
          durationInMonth: filter.months,
          centerId: ref.read(centerIdFilterProvider),
        );
  }
}

final clustersListProvider =
    AsyncNotifierProvider.autoDispose<
      ClustersListNotifier,
      PagedState<Cluster>
    >(ClustersListNotifier.new);

/// One cluster with its subject menu.
final clusterDetailProvider = FutureProvider.autoDispose.family<Cluster, int>(
  (ref, id) => ref.watch(clustersRepositoryProvider).getById(id),
);

/// Every cluster by name, for the pickers.
final clusterOptionsProvider = FutureProvider.autoDispose<List<NamedItem>>(
  (ref) => ref.watch(clustersRepositoryProvider).getOptions(),
);

/// The catalog of subjects, for a cluster's menu.
final subjectOptionsProvider = FutureProvider.autoDispose<List<NamedItem>>(
  (ref) => ref.watch(clustersRepositoryProvider).getSubjects(),
);

/// How many cluster groups of one cluster the card lists; more are found in "Cluster groups".
const clusterCohortsPageSize = 50;

/// The cluster groups of one cluster, every status, for its card.
final clusterCohortsProvider = FutureProvider.autoDispose
    .family<PaginatedResponse<ClusterGroup>, int>(
      (ref, clusterId) => ref
          .watch(clusterGroupsRepositoryProvider)
          .getPage(
            pageNumber: 1,
            pageSize: clusterCohortsPageSize,
            clusterId: clusterId,
            centerId: ref.watch(centerIdFilterProvider),
          ),
    );
