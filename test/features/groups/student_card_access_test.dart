import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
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

  test('a student, a plain user and no role do not', () {
    expect(canOpenStudentCard(Role.student), isFalse);
    expect(canOpenStudentCard(Role.user), isFalse);
    expect(canOpenStudentCard(null), isFalse);
  });

  test('every role is decided on purpose', () {
    // A new role in the enum must be added to one of the lists above.
    expect(Role.values, hasLength(6));
  });
}
