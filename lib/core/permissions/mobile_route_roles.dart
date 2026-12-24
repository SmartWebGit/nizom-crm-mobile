import 'package:nizom_crm_mobile/core/permissions/role.dart';

/// Roles allowed on routes that exist only in the mobile app, so the web's `ROUTE_PERMISSIONS`
/// (mirrored in the generated `route_roles.dart`) has no rule for them. Written by hand; when the web
/// gets a rule for the same path, the generated one wins and the line here goes.
const Map<String, Set<Role>> mobileRouteRoles = {
  // The mentor's own week (GET /api/Mentor/dashboard); only a mentor has a link to it.
  '/profile/schedule': {Role.mentor},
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
  // Every operation of a student's wallet for the staff, from the student's card.
  '/students/:id/wallet': {Role.superAdmin, Role.admin, Role.manager},
  // Every SMS about a student (GET /api/sms/logs?studentId=), from the student's card.
  '/students/:id/sms': {Role.superAdmin, Role.admin, Role.manager},
  // The month's debtors (GET /api/Dashboard/debts), from the staff home.
  '/debtors': {Role.superAdmin, Role.admin, Role.manager},
  // Payments due this week (GET /api/Dashboard/upcoming-payments), from the front desk's home.
  '/payments-due': {Role.superAdmin, Role.admin, Role.manager},
  // The till of one day (GET /api/Transaction/daily-report, both directions).
  '/finance/day': {Role.superAdmin, Role.admin, Role.manager},
  // The branch's month in money (GET /api/Finance/monthly-report).
  '/finance/month': {Role.superAdmin, Role.admin, Role.manager},
  // One payroll record of the month (GET /api/Payroll/records/{id}), from a row of the salary screen.
  '/finance/salary/records/:id': {Role.superAdmin, Role.manager},
  // One person of the month's timesheet (a teacher's days or an employee's marks).
  '/timesheet/:kind/:id': {Role.superAdmin, Role.manager},
  // One course's card (GET /api/Course/{id}), from a row of "Courses".
  '/courses/:id': {Role.superAdmin, Role.admin, Role.manager},
  // One classroom's card with its day (GET /api/Classroom/{id}/schedule), from "Classrooms".
  '/auditoriums/:id': {Role.superAdmin, Role.admin, Role.manager},
  // The branch's cluster groups for the staff: `/cluster-groups` is the mentor's tab of the bar, so
  // the staff get their own paths (the web's `/cluster-groups*` links are sent here).
  '/cohorts': {Role.superAdmin, Role.admin, Role.manager},
  '/cohorts/create': {Role.superAdmin, Role.admin, Role.manager},
  '/cohorts/:id': {Role.superAdmin, Role.admin, Role.manager},
  // The branch's feed of events (GET /api/Activities/recent), from "More".
  '/activity': {Role.superAdmin, Role.admin, Role.manager},
  // Staff tasks (GET /api/tasks): the reviewers' list and card from "More", and the mentor's and
  // the user's own tasks from the profile (the server gives them only the tasks set for them).
  // The web has no such screen.
  '/tasks': {Role.superAdmin, Role.admin, Role.manager, Role.mentor, Role.user},
  '/tasks/:id': {
    Role.superAdmin,
    Role.admin,
    Role.manager,
    Role.mentor,
    Role.user,
  },
  // Client complaints about online receipts (GET /api/ReceiptComplaints): the manager's and
  // SuperAdmin's; Admin gets 403 (the cashier must not read complaints about themselves). On
  // the web they are a tab of cash control, here a screen of their own.
  '/complaints': {Role.superAdmin, Role.manager},
  // The search over the whole app (the web's Ctrl+K palette): people, groups, screens, actions.
  '/search': {Role.superAdmin, Role.admin, Role.manager},
  // The staff's "More" tab: links to the branch's screens, each with its own rule.
  '/more': {Role.superAdmin, Role.admin, Role.manager},
};

/// Roles the mobile app lets onto a route of the web on top of the web's own rule, because the web
/// has no such screen for them. Empty since the web opened the bell to every role (2026-12-11);
/// the student's line for `/notifications` went with it.
const Map<String, Set<Role>> mobileExtraRouteRoles = {};
