import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';

/// What the user typed/picked above the groups list. `null` = no filter. The status is the folder
/// tab on screen: active first.
class GroupsFilter {
  const GroupsFilter({
    this.search = '',
    this.status = GroupStatus.active,
    this.courseId,
    this.mentorId,
  });

  final String search;
  final GroupStatus? status;
  final int? courseId;
  final int? mentorId;
}

/// Each setter builds the filter anew rather than `copyWith`: a copyWith cannot set a field back to
/// null ("All").
class GroupsFilterController extends Notifier<GroupsFilter> {
  @override
  GroupsFilter build() => const GroupsFilter();

  void setSearch(String value) => state = GroupsFilter(
    search: value,
    status: state.status,
    courseId: state.courseId,
    mentorId: state.mentorId,
  );

  void setStatus(GroupStatus? value) => state = GroupsFilter(
    search: state.search,
    status: value,
    courseId: state.courseId,
    mentorId: state.mentorId,
  );

  void setCourse(int? value) => state = GroupsFilter(
    search: state.search,
    status: state.status,
    courseId: value,
    mentorId: state.mentorId,
  );

  void setMentor(int? value) => state = GroupsFilter(
    search: state.search,
    status: state.status,
    courseId: state.courseId,
    mentorId: value,
  );
}

final groupsFilterProvider =
    NotifierProvider.autoDispose<GroupsFilterController, GroupsFilter>(
      GroupsFilterController.new,
    );
