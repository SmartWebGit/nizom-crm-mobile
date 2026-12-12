import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// The roles an employee can have, and the numbers the server takes for them. Who may give or take
/// a role is the web's hierarchy (`canManageRole`).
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

  /// The roles [actor] may give (and the employees of those roles they may change): the web's own
  /// hierarchy, `canManageRole` in `core/permissions`.
  static List<Role> below(Role? actor) => [
    for (final role in all)
      if (canManageRole(actor, role)) role,
  ];

  /// May [actor] change or delete an employee of [target]'s role.
  static bool mayManage(Role? actor, Role? target) =>
      canManageRole(actor, target);
}
