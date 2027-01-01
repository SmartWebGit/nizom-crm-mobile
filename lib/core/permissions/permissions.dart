import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/mobile_route_roles.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/permissions/route_roles.dart';

export 'route_roles.dart';

/// Whether [role] may perform [action]. The one place UI code asks about rights.
bool can(Role? role, AppAction action) {
  if (role == null) return false;
  return appActionRoles[action]?.contains(role) ?? false;
}

/// Staff role rank: SuperAdmin > Manager > Admin > everyone else (`app/config/actions.ts`).
/// A role can be granted, and an employee created/changed/deleted, only below one's own rank.
const Map<Role, int> roleRank = {
  Role.superAdmin: 3,
  Role.manager: 2,
  Role.admin: 1,
};

int getRoleRank(Role? role) => role == null ? 0 : (roleRank[role] ?? 0);

/// Whether [actorRole] may grant [targetRole] or manage a user who has it —
/// [Role.superAdmin] may do anything, except `Role.parent`, which is never granted or edited in CRM
/// (`nizom-docs/api/parent-auth.md`).
bool canManageRole(Role? actorRole, Role? targetRole) {
  if (actorRole == null || targetRole == null) return false;
  if (actorRole == Role.parent || targetRole == Role.parent) return false;
  return actorRole == Role.superAdmin ||
      getRoleRank(actorRole) > getRoleRank(targetRole);
}

/// What an actor may do with an employee row in `/employees`.
class EmployeeRowAccess {
  const EmployeeRowAccess({
    required this.canView,
    required this.canEdit,
    required this.canDelete,
  });

  static const none = EmployeeRowAccess(
    canView: false,
    canEdit: false,
    canDelete: false,
  );

  final bool canView;
  final bool canEdit;
  final bool canDelete;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmployeeRowAccess &&
          other.canView == canView &&
          other.canEdit == canEdit &&
          other.canDelete == canDelete;

  @override
  int get hashCode => Object.hash(canView, canEdit, canDelete);
}

/// What [actorRole] may do with an employee row. Editing and deleting go by the role hierarchy;
/// one's own record is view-only — a user changes their photo, email and password from the profile,
/// the rest is changed by a higher role.
EmployeeRowAccess getEmployeeRowAccess({
  required Role? actorRole,
  required Role? employeeRole,
  Object? actorId,
  Object? employeeId,
}) {
  if (actorRole == null || employeeRole == null) {
    return EmployeeRowAccess.none;
  }

  final actorIdText = actorId?.toString();
  final employeeIdText = employeeId?.toString();
  final isSelf =
      actorIdText != null &&
      actorIdText.isNotEmpty &&
      employeeIdText != null &&
      employeeIdText.isNotEmpty &&
      actorIdText == employeeIdText;
  if (isSelf) {
    return const EmployeeRowAccess(
      canView: true,
      canEdit: false,
      canDelete: false,
    );
  }

  // A SuperAdmin isn't changed through the employees list, not even by another SuperAdmin.
  if (employeeRole == Role.superAdmin) {
    return actorRole == Role.superAdmin
        ? const EmployeeRowAccess(
            canView: true,
            canEdit: false,
            canDelete: false,
          )
        : EmployeeRowAccess.none;
  }

  return canManageRole(actorRole, employeeRole)
      ? const EmployeeRowAccess(canView: true, canEdit: true, canDelete: true)
      : EmployeeRowAccess.none;
}

List<String> _splitPath(String path) {
  final clean = path.split('?').first.split('#').first;
  return clean.split('/').where((s) => s.isNotEmpty).toList(growable: false);
}

/// `:param` matches any one segment; a trailing `*` matches the rest of the
/// path, the bare prefix included (`/dashboard/*` covers `/dashboard`).
bool _matchesPattern(List<String> patternSegments, List<String> pathSegments) {
  final wildcard = patternSegments.isNotEmpty && patternSegments.last == '*';
  final fixed = wildcard
      ? patternSegments.sublist(0, patternSegments.length - 1)
      : patternSegments;
  if (wildcard
      ? pathSegments.length < fixed.length
      : fixed.length != pathSegments.length) {
    return false;
  }
  for (var i = 0; i < fixed.length; i++) {
    final pat = fixed[i];
    if (pat.startsWith(':')) continue;
    if (pat != pathSegments[i]) return false;
  }
  return true;
}

int _literalSegmentCount(List<String> patternSegments) =>
    patternSegments.where((s) => !s.startsWith(':') && s != '*').length;

/// The rules of every route: the web's (generated) win over the mobile-only ones for the same path,
/// and [mobileExtraRouteRoles] adds roles to a web rule.
final Map<String, Set<Role>> _routeRules = {
  ...mobileRouteRoles,
  ...routeRoles,
  for (final MapEntry(:key, :value) in mobileExtraRouteRoles.entries)
    key: {...?routeRoles[key], ...?mobileRouteRoles[key], ...value},
};

/// Whether [role] may open [path]. Matches segment-by-segment with `:param` support;
/// the most specific matching route pattern wins, like `canAccess` on the web.
bool canAccessPath(Role role, String path) {
  final pathSegments = _splitPath(path);
  String? bestPattern;
  var bestLiteralCount = -1;

  for (final pattern in _routeRules.keys) {
    final patternSegments = _splitPath(pattern);
    if (!_matchesPattern(patternSegments, pathSegments)) continue;

    final literalCount = _literalSegmentCount(patternSegments);
    final isMoreSpecific =
        bestPattern == null ||
        literalCount > bestLiteralCount ||
        (literalCount == bestLiteralCount &&
            pattern.length > bestPattern.length);
    if (isMoreSpecific) {
      bestPattern = pattern;
      bestLiteralCount = literalCount;
    }
  }

  // A parent is strictly allowlisted to home, profile and routes explicitly listing Role.parent;
  // unknown paths never fall through to allowed.
  if (bestPattern == null) {
    if (role != Role.parent) return true;
    final clean = path.split('?').first.split('#').first;
    return clean == '/' || clean == '/profile';
  }
  return _routeRules[bestPattern]!.contains(role);
}
