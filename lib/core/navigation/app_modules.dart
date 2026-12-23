import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Route paths, so no screen types a path by hand.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';

  /// The language choice before the very first login on this phone.
  static const language = '/language';
  static const forgotPassword = '/forgot-password';
  static const home = '/';
  static const groups = '/groups';

  /// Prefix of a group's screens opened over a screen without the bottom bar (`overBarPath`). Not to
  /// be typed in a link: the router adds it by itself.
  static const overBar = '/over';

  /// The mentor's students (a button in the header of "My groups").
  static const myStudents = '$groups/students';

  /// One student of a group (opened from the group's tabs).
  static String groupStudent(int groupId, int studentId) =>
      '$groups/$groupId/students/$studentId';

  /// Journal of one group (opened from the group's screen).
  static String groupJournal(int groupId) => '$groups/$groupId/journal';

  /// The mentor's cluster groups; the path of the web.
  static const clusterGroups = '/cluster-groups';

  /// One cluster group with its subjects.
  static String clusterGroup(int id) => '$clusterGroups/$id';

  /// The clusters themselves, the programs (from "More"), and one cluster's card.
  static const clusters = '/clusters';
  static String cluster(int id) => '$clusters/$id';

  /// The branch's cluster groups for the staff (from "More"). Mobile only: `/cluster-groups` is the
  /// mentor's tab, so the staff's links to it are sent here (`staffClusterPath`).
  static const cohorts = '/cohorts';
  static const cohortCreate = '$cohorts/create';
  static String cohort(int id) => '$cohorts/$id';

  /// The form of a new cluster group, with [clusterId] picked when it comes from a cluster's card.
  static String cohortCreateFor(int? clusterId) => clusterId == null
      ? cohortCreate
      : Uri(
          path: cohortCreate,
          queryParameters: {'clusterId': '$clusterId'},
        ).toString();

  static const students = '/students';

  /// One student's card for the branch's staff (from "Students" and the staff home).
  static String studentCard(int id) => '$students/$id';

  /// Every operation of a student's wallet, for the staff ("All operations" on the card).
  static String studentWalletHistory(int id) => '$students/$id/wallet';

  /// Every SMS about a student, for the staff ("All SMS" on the card).
  static String studentSms(int id) => '$students/$id/sms';

  /// Every debtor of the month (from the staff home).
  static const debtors = '/debtors';

  /// Applications to study, new ones first (from the front desk's home).
  static const candidates = '/candidates';

  /// The branch's teachers (from "More") and one teacher's card for the staff.
  static const mentors = '/mentors';
  static String mentorCard(int id) => '$mentors/$id';
  static const timesheet = '/timesheet';
  static String timesheetPerson({required bool mentor, required int id}) =>
      '$timesheet/${mentor ? 'mentor' : 'employee'}/$id';
  static const salary = '/finance/salary';
  static String salaryRecord(int id) => '$salary/records/$id';
  static const employees = '/employees';
  static String employeeCard(int id) => '$employees/$id';

  /// Study and catalogs of the branch (from "More" → "Study"), the paths of the web.
  static const courses = '/courses';
  static String courseCard(int id) => '$courses/$id';
  static const classrooms = '/auditoriums';
  static String classroomCard(int id) => '$classrooms/$id';
  static const subjects = '/settings/subjects';
  static const unmarkedLessons = '/unmarked-lessons';

  /// The same list narrowed to a teacher's month (from their salary).
  static String unmarkedLessonsOf({
    required int mentorId,
    required int month,
    required int year,
  }) => Uri(
    path: unmarkedLessons,
    queryParameters: {
      'mentorId': '$mentorId',
      'from': formatApiDate(DateTime(year, month)),
      'to': formatApiDate(DateTime(year, month + 1, 0)),
    },
  ).toString();

  /// What happened lately in the branch (from "More", `GET /api/Activities/recent`). Mobile only.
  static const activity = '/activity';

  /// Client complaints about online receipts (Manager, SuperAdmin). Mobile only.
  static const complaints = '/complaints';

  /// The branch's staff tasks (from "More") and one task's card. Mobile only: the web has no tasks
  /// screen (`nizom-docs/api/tasks.md`).
  static const tasks = '/tasks';
  static String task(int id) => '$tasks/$id';

  /// Every payment due in the next days (from the front desk's home).
  static const upcomingPayments = '/payments-due';

  /// The branch's income and expenses of a period, with the totals (`/finance/*` of the web).
  static const financeIncome = '/finance/income';
  static const financeExpenses = '/finance/expenses';

  /// The till of one day: income and expenses side by side (mobile only).
  static const financeDay = '/finance/day';

  /// The branch's month in money (`GET /api/Finance/monthly-report`, mobile only).
  static const financeMonth = '/finance/month';

  /// The manager's check of the cashiers.
  static const cashControl = '/cash-control';

  /// Forgiven debts of the students.
  static const debtWriteOffs = '/debt-write-offs';

  /// The branch's reports (`/reports/*` of the web): the list, the analytics, "Needs attention"
  /// and one report by its key with filters and Excel.
  static const reports = '/reports';
  static const reportsAnalytics = '$reports/analytics';
  static const reportsAttention = '$reports/attention';
  static String report(String key) => '$reports/${Uri.encodeComponent(key)}';

  /// The tabs of the web's dashboard the staff home does not already show (`/dashboard/*`): money
  /// by day and by course, growth by month, attendance, topics and homework, and the day's rooms.
  static const dashboardFinance = '/dashboard/finance';
  static const dashboardTrends = '/dashboard/trends';
  static const dashboardJournal = '/dashboard/journal';
  static const dashboardLessons = '/dashboard/lesson-plans';
  static const dashboardSchedule = '/dashboard/schedule';

  /// The branch's automatic SMS: switches and texts (`/settings/*` paths of the web).
  static const smsTemplates = '/settings/sms-templates';

  /// Every SMS of the branch and the campaigns; a new campaign.
  static const sms = '/settings/sms-logs';
  static const smsNew = '$sms/new';

  /// The branch's SMS balance and its movements: a tab of [sms] (the web's `?tab=balance`).
  static const smsBalance = '$sms?tab=balance';

  /// Which notifications the branch's people get.
  static const notificationSettings = '/settings/notifications';

  /// Who changed what, the exports of lists and the logins: read only.
  static const audit = '/settings/audit';
  static const exportLogs = '/settings/export-logs';
  static const loginLog = '/settings/login-log';

  /// The receipt printers of the branch and the look of the receipt.
  static const printers = '/settings/printers';

  /// The staff's "More": every screen of the branch without a tab of its own.
  static const more = '/more';
  static const profile = '/profile';
  static const profileSchedule = '/profile/schedule';

  /// The student's wallet: what to pay and the latest operations (from the wallet on the home, the
  /// profile and a money notification).
  static const studentWallet = '/profile/wallet';

  /// Every operation of the student's wallet, page by page ("All operations" of the wallet).
  static const walletHistory = '/profile/wallet/history';

  /// Every mentor comment to the student, page by page (from the profile's "Study" group).
  static const studentComments = '/profile/comments';

  /// The student's coming lessons, a tab of the bottom bar.
  static const studentSchedule = '/schedule';
  static const mySalary = '/my-salary';

  /// The mentor's notifications (the bell on "Today").
  static const notifications = '/notifications';

  /// Living UI kit, debug builds only (long press on the version in the profile).
  static const uiKit = '/ui-kit';

  /// Screens a person without a session may open. A new one is added here and in the router.
  static const Set<String> anonymous = {login, forgotPassword};
}

/// One entry of the bottom navigation and of the home quick links. A new module is one more item
/// in [appModules] (plus its route in the router and, if protected, in `routeRoles`).
class AppModule {
  const AppModule({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isVisibleFor,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
  final bool Function(Role role) isVisibleFor;
}

bool _everyone(Role role) => true;

/// Same visibility rules as the web sidebar (`navigation.ts` + `useCan`).
///
/// Mentor (DESIGN.md, "Нижнее меню"): Сегодня, Группы, Кластеры, Зарплата, Профиль. The mentor's home
/// is the same route as everyone's, only named and drawn as "Today".
///
/// Student (the web's student desk, no canvas): Главная, Группы, Расписание, Профиль.
final List<AppModule> appModules = [
  AppModule(
    path: AppRoutes.home,
    icon: LucideIcons.calendarDays,
    selectedIcon: LucideIcons600.calendarDays,
    label: (l10n) => l10n.navToday,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.home,
    icon: LucideIcons.house,
    selectedIcon: LucideIcons600.house,
    label: (l10n) => l10n.navHome,
    isVisibleFor: (role) => role != Role.mentor,
  ),
  AppModule(
    path: AppRoutes.groups,
    icon: LucideIcons.users,
    selectedIcon: LucideIcons600.users,
    label: (l10n) => l10n.navGroups,
    isVisibleFor: (role) =>
        can(role, AppAction.groupsView) ||
        role == Role.mentor ||
        role == Role.student,
  ),
  AppModule(
    path: AppRoutes.studentSchedule,
    icon: LucideIcons.calendarDays,
    selectedIcon: LucideIcons600.calendarDays,
    label: (l10n) => l10n.navSchedule,
    isVisibleFor: (role) => role == Role.student,
  ),
  AppModule(
    path: AppRoutes.clusterGroups,
    icon: LucideIcons.layers,
    selectedIcon: LucideIcons600.layers,
    label: (l10n) => l10n.navClusters,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.mySalary,
    icon: LucideIcons.wallet,
    selectedIcon: LucideIcons600.wallet,
    label: (l10n) => l10n.navSalary,
    isVisibleFor: (role) => role == Role.mentor,
  ),
  AppModule(
    path: AppRoutes.students,
    icon: LucideIcons.graduationCap,
    selectedIcon: LucideIcons600.graduationCap,
    label: (l10n) => l10n.navStudents,
    isVisibleFor: (role) => can(role, AppAction.studentsViewSensitive),
  ),
  AppModule(
    path: AppRoutes.more,
    icon: LucideIcons.layoutGrid,
    selectedIcon: LucideIcons600.layoutGrid,
    label: (l10n) => l10n.navMore,
    isVisibleFor: (role) => canAccessPath(role, AppRoutes.more),
  ),
  AppModule(
    path: AppRoutes.profile,
    icon: LucideIcons.user,
    selectedIcon: LucideIcons600.user,
    label: (l10n) => l10n.navProfile,
    isVisibleFor: _everyone,
  ),
];

List<AppModule> visibleModules(Role role) =>
    appModules.where((module) => module.isVisibleFor(role)).toList();
