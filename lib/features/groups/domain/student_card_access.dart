import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

/// Whether [role] may open a student's card: the people who teach or manage the group. A student
/// does not look into another student's month.
bool canOpenStudentCard(Role? role) =>
    role == Role.superAdmin ||
    role == Role.admin ||
    role == Role.manager ||
    role == Role.mentor;

/// Whether [role] sees the group as one of its students: their own lessons and the rating by
/// points, without the class list, the journal and anyone else's attendance.
bool seesGroupAsMember(Role? role) => role == Role.student;

/// Whether [role] reads the journal of [group]: staff and mentors always; a student once the group
/// has started, finished ones included. The server opens the journal to a student of a group they
/// have not left, whatever its status (`GroupCurrentlyAttendedBy`, `nizom-docs/api/journal.md` §2);
/// a group not started has no lessons yet, and an unknown status is not guessed at.
bool seesGroupJournal(Role? role, Group group) =>
    !seesGroupAsMember(role) ||
    group.status == GroupStatus.active ||
    group.status == GroupStatus.completed;

/// A student's own groups in the order they care about: the ones going on, then those not started
/// yet, the finished ones last; by name inside each. The server sends them by name only.
List<Group> memberGroupsOrder(List<Group> groups) {
  int rank(Group group) => switch (group.status) {
    GroupStatus.active => 0,
    GroupStatus.inactive => 1,
    GroupStatus.completed => 2,
    null => 1,
  };
  return [...groups]..sort((a, b) {
    final byStatus = rank(a).compareTo(rank(b));
    return byStatus != 0
        ? byStatus
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
}
