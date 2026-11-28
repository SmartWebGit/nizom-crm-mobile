import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_schedule.dart';

/// The order of the mentor's group list (DESIGN.md, "Мои группы").
enum GroupsSort { nextLesson, name, lowAttendance }

final groupsSortProvider = StateProvider.autoDispose<GroupsSort>(
  (ref) => GroupsSort.nextLesson,
);

/// [groups] in the order of [sort]. A group without attendance goes after those that have it.
List<Group> sortGroups(
  List<Group> groups,
  GroupsSort sort, {
  required DateTime clock,
  required Map<int, int> attendance,
}) {
  int byName(Group a, Group b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  return [...groups]..sort((a, b) {
    final order = switch (sort) {
      GroupsSort.nextLesson => GroupSchedule(
        a,
        clock,
      ).minutesToNext.compareTo(GroupSchedule(b, clock).minutesToNext),
      GroupsSort.name => 0,
      GroupsSort.lowAttendance => (attendance[a.id] ?? 101).compareTo(
        attendance[b.id] ?? 101,
      ),
    };
    return order != 0 ? order : byName(a, b);
  });
}
