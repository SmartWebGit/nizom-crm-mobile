import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_status.dart';

/// What the user typed/picked above the groups list. `null` = no filter. The status is the folder
/// tab on screen: active first.
class GroupsFilter {
  const GroupsFilter({
    this.search = '',
    this.status = GroupStatus.active,
    this.courseId,
  });

  final String search;
  final GroupStatus? status;
  final int? courseId;
}

class GroupsFilterController extends AutoDisposeNotifier<GroupsFilter> {
  @override
  GroupsFilter build() => const GroupsFilter();

  void setSearch(String value) => state = GroupsFilter(
    search: value,
    status: state.status,
    courseId: state.courseId,
  );

  // Not `copyWith`: a copyWith cannot set a field back to null ("All").
  void setStatus(GroupStatus? value) => state = GroupsFilter(
    search: state.search,
    status: value,
    courseId: state.courseId,
  );

  void setCourse(int? value) => state = GroupsFilter(
    search: state.search,
    status: state.status,
    courseId: value,
  );
}

final groupsFilterProvider =
    NotifierProvider.autoDispose<GroupsFilterController, GroupsFilter>(
      GroupsFilterController.new,
    );
