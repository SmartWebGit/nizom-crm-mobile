import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Roles allowed on routes that exist only in the mobile app, so the web's `ROUTE_PERMISSIONS`
/// (mirrored in the generated `route_roles.dart`) has no rule for them. Written by hand; when the web
/// gets a rule for the same path, the generated one wins and the line here goes.
const Map<String, Set<Role>> mobileRouteRoles = {
  // The mentor's own week (GET /api/Mentor/dashboard); only a mentor has a link to it.
  '/profile/schedule': {Role.mentor},
  // The student's own cabinet: study, payments, wallet; only a student has a link to it.
  '/profile/cabinet': {Role.student},
  // The student's wallet: what to pay (payment-summary) and the latest operations.
  '/profile/wallet': {Role.student},
  // Every operation of the student's wallet (GET /api/StudentAccounts/student/{id}/logs).
  '/profile/wallet/history': {Role.student},
  // Every mentor comment to the student (GET /api/Journal/student/{id}/comments), page by page.
  '/profile/comments': {Role.student},
  // The student's coming lessons (GET /api/Student/{id}/upcoming-lessons), a tab of the bar.
  '/schedule': {Role.student},
  // The mentor's students (GET /api/Student/filter); only a mentor has a link to it.
  '/groups/students': {Role.mentor},
};

/// Roles the mobile app lets onto a route of the web on top of the web's own rule, because the web
/// has no such screen for them. A student never signs in to the web CRM, yet since 2026-12-07 gets
/// notifications of their own (`nizom-docs/changes/2026-12-07-notifications-student.md`).
const Map<String, Set<Role>> mobileExtraRouteRoles = {
  '/notifications': {Role.student},
};
