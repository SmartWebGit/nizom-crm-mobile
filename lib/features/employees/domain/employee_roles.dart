import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// The roles an employee can have, and who may give or take them (the hierarchy of
/// `nizom-docs/api/users-employees.md`: SuperAdmin > Manager > Admin > the rest). A person works
/// only with those below their own role.
abstract final class EmployeeRoles {
  /// The roles a login of an employee can carry.
  static const all = [Role.admin, Role.manager, Role.user];

  /// The numbers the server takes in `Role`: `0` Admin, `1` Manager, `5` User.
  static int apiValue(Role role) => switch (role) {
    Role.admin => 0,
    Role.manager => 1,
    Role.superAdmin => 3,
    _ => 5,
  };

  /// The roles [actor] may give (and the employees of those roles they may change).
  static List<Role> below(Role? actor) => switch (actor) {
    Role.superAdmin => all,
    Role.manager => const [Role.admin, Role.user],
    Role.admin => const [Role.user],
    _ => const [],
  };

  /// May [actor] change or delete an employee of [target]'s role.
  static bool mayManage(Role? actor, Role? target) =>
      target != null && below(actor).contains(target);
}
