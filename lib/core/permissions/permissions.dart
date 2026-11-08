import 'app_action.dart';
import 'role.dart';

/// Whether [role] may perform [action]. The one place UI code asks about rights.
bool can(Role? role, AppAction action) {
  if (role == null) return false;
  return appActionRoles[action]?.contains(role) ?? false;
}

/// Roles allowed on each mobile route. Mirror of `ROUTE_PERMISSIONS` in the web's
/// `app/config/permissions.ts`; add a route here in the same change that registers it in the router.
/// A route that is not listed is open to every signed-in role.
const Map<String, Set<Role>> routeRoles = {
  '/students': {
    Role.superAdmin,
    Role.admin,
    Role.manager,
    Role.mentor,
    Role.student,
  },
  '/groups': {
    Role.superAdmin,
    Role.admin,
    Role.manager,
    Role.mentor,
    Role.student,
  },
};

/// Whether [role] may open [path]. The most specific (longest) matching route wins, like on the web.
bool canAccessPath(Role role, String path) {
  String? best;
  for (final pattern in routeRoles.keys) {
    final matches = path == pattern || path.startsWith('$pattern/');
    if (matches && (best == null || pattern.length > best.length)) {
      best = pattern;
    }
  }
  if (best == null) return true;
  return routeRoles[best]!.contains(role);
}
