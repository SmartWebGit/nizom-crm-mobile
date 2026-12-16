import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';

/// What is typed above the list, the folder tab on screen (active first) and, for the staff, the
/// cluster the list is narrowed to.
class ClusterGroupsFilter {
  const ClusterGroupsFilter({
    this.search = '',
    this.status = GroupStatus.active,
    this.clusterId,
  });

  final String search;
  final GroupStatus status;
  final int? clusterId;

  ClusterGroupsFilter copyWith({
    String? search,
    GroupStatus? status,
    int? Function()? clusterId,
  }) => ClusterGroupsFilter(
    search: search ?? this.search,
    status: status ?? this.status,
    clusterId: clusterId == null ? this.clusterId : clusterId(),
  );
}

class ClusterGroupsFilterController extends Notifier<ClusterGroupsFilter> {
  @override
  ClusterGroupsFilter build() => const ClusterGroupsFilter();

  void setSearch(String value) => state = state.copyWith(search: value);

  void setStatus(GroupStatus value) => state = state.copyWith(status: value);

  /// `null`: every cluster.
  void setCluster(int? value) => state = state.copyWith(clusterId: () => value);
}

final clusterGroupsFilterProvider =
    NotifierProvider.autoDispose<
      ClusterGroupsFilterController,
      ClusterGroupsFilter
    >(ClusterGroupsFilterController.new);
