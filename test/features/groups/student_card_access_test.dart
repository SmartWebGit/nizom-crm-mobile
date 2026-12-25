import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/student_card_access.dart';

void main() {
  test('staff who teach or manage the group open a student card', () {
    for (final role in [
      Role.superAdmin,
      Role.admin,
      Role.manager,
      Role.mentor,
    ]) {
      expect(canOpenStudentCard(role), isTrue, reason: role.name);
    }
  });

  test('a student, a parent, a plain user and no role do not', () {
    expect(canOpenStudentCard(Role.student), isFalse);
    expect(canOpenStudentCard(Role.parent), isFalse);
    expect(canOpenStudentCard(Role.user), isFalse);
    expect(canOpenStudentCard(null), isFalse);
  });

  test('a student reads the journal of a group once it has started', () {
    Group group(GroupStatus? status) =>
        Group.fromJson({'id': 1, 'name': 'A', 'status': status?.value});
    expect(seesGroupJournal(Role.student, group(GroupStatus.active)), isTrue);
    expect(
      seesGroupJournal(Role.student, group(GroupStatus.completed)),
      isTrue,
    );
    for (final status in [GroupStatus.inactive, null]) {
      expect(
        seesGroupJournal(Role.student, group(status)),
        isFalse,
        reason: '$status',
      );
      // Staff and mentors are not limited here: the server decides for them.
      expect(seesGroupJournal(Role.mentor, group(status)), isTrue);
    }
  });

  test("a student's groups: going ones, then not started, finished last", () {
    Group group(String name, int status) =>
        Group.fromJson({'id': name.hashCode, 'name': name, 'status': status});
    final ordered = memberGroupsOrder([
      group('Б завершена', 2),
      group('В идёт', 0),
      group('Г скоро', 1),
      group('А идёт', 0),
    ]);
    expect(ordered.map((g) => g.name), [
      'А идёт',
      'В идёт',
      'Г скоро',
      'Б завершена',
    ]);
  });

  test('every role is decided on purpose', () {
    // A new role in the enum must be added to one of the lists above.
    expect(Role.values, hasLength(7));
  });
}
