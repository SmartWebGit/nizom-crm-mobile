import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Roles allowed on routes that exist only in the mobile app, so the web's `ROUTE_PERMISSIONS`
/// (mirrored in the generated `route_roles.dart`) has no rule for them. Written by hand; when the web
/// gets a rule for the same path, the generated one wins and the line here goes.
const Map<String, Set<Role>> mobileRouteRoles = {
  // The mentor's own week (GET /api/Mentor/dashboard); only a mentor has a link to it.
  '/profile/schedule': {Role.mentor},
  // The student's own cabinet: study, payments, wallet; only a student has a link to it.
  '/profile/cabinet': {Role.student},
  // The mentor's students (GET /api/Student/filter); only a mentor has a link to it.
  '/groups/students': {Role.mentor},
};
