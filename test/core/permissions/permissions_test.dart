import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

void main() {
  test('can() follows the generated action table', () {
    expect(can(Role.admin, AppAction.studentsViewSensitive), isTrue);
    expect(can(Role.student, AppAction.studentsViewSensitive), isFalse);
    expect(can(null, AppAction.groupsView), isFalse);
  });

  test('canAccessPath blocks the plain User role from listed routes only', () {
    expect(canAccessPath(Role.user, '/students'), isFalse);
    expect(canAccessPath(Role.user, '/groups/5'), isFalse);
    expect(canAccessPath(Role.user, '/profile'), isTrue);
    expect(canAccessPath(Role.student, '/groups'), isTrue);
  });

  test('bottom bar shows modules per role', () {
    List<String> paths(Role r) => visibleModules(r).map((m) => m.path).toList();
    expect(paths(Role.admin), ['/', '/groups', '/students', '/profile']);
    expect(paths(Role.student), ['/', '/groups', '/profile']);
    expect(paths(Role.user), ['/', '/profile']);
  });
}
