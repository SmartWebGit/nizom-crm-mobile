import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';

/// What is typed above the list and the folder tab on screen: active first.
class ClusterGroupsFilter {
  const ClusterGroupsFilter({
    this.search = '',
    this.status = GroupStatus.active,
  });

  final String search;
  final GroupStatus status;
}

class ClusterGroupsFilterController
    extends AutoDisposeNotifier<ClusterGroupsFilter> {
  @override
  ClusterGroupsFilter build() => const ClusterGroupsFilter();

  void setSearch(String value) =>
      state = ClusterGroupsFilter(search: value, status: state.status);

  void setStatus(GroupStatus value) =>
      state = ClusterGroupsFilter(search: state.search, status: value);
}

final clusterGroupsFilterProvider =
    NotifierProvider.autoDispose<
      ClusterGroupsFilterController,
      ClusterGroupsFilter
    >(ClusterGroupsFilterController.new);
