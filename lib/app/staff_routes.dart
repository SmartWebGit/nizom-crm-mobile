import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/staff_settings_routes.dart';
import 'package:nizom_crm_mobile/app/staff_work_routes.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/screens/classroom_screen.dart';
import 'package:nizom_crm_mobile/features/classrooms/presentation/screens/classrooms_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_create_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_group_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/cluster_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/clusters_screen.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/screens/staff_cluster_groups_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/screens/course_screen.dart';
import 'package:nizom_crm_mobile/features/courses/presentation/screens/courses_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_finance_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_journal_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_lessons_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_trends_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/debtors_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/upcoming_payments_screen.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/screens/employee_screen.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/screens/employees_screen.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_control_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_flow_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/daily_cash_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/debt_write_offs_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/monthly_report_screen.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentor_screen.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentors_screen.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_analytics_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_attention_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/reports_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_month_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';
import 'package:nizom_crm_mobile/features/subjects/presentation/screens/subjects_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_person_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_screen.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/screens/unmarked_lessons_screen.dart';

/// The branch's screens the staff open from their home and from "More". Each covers the whole app,
/// tab bar included ([root] is the app's root navigator), and comes back with "‹". Who may open one
/// is the rule of its path (`canAccessPath`), checked by the router.
List<RouteBase> staffScreenRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: AppRoutes.debtors,
    parentNavigatorKey: root,
    builder: (_, _) => const DebtorsScreen(),
  ),
  GoRoute(
    path: AppRoutes.upcomingPayments,
    parentNavigatorKey: root,
    builder: (_, _) => const UpcomingPaymentsScreen(),
  ),
  GoRoute(
    path: AppRoutes.candidates,
    parentNavigatorKey: root,
    builder: (_, _) => const CandidatesScreen(),
  ),
  GoRoute(
    path: AppRoutes.financeIncome,
    parentNavigatorKey: root,
    builder: (_, _) => const CashFlowScreen(type: CashFlowType.income),
  ),
  GoRoute(
    path: AppRoutes.financeExpenses,
    parentNavigatorKey: root,
    builder: (_, _) => const CashFlowScreen(type: CashFlowType.expense),
  ),
  GoRoute(
    path: AppRoutes.financeDay,
    parentNavigatorKey: root,
    builder: (_, _) => const DailyCashScreen(),
  ),
  GoRoute(
    path: AppRoutes.financeMonth,
    parentNavigatorKey: root,
    builder: (_, _) => const MonthlyReportScreen(),
  ),
  GoRoute(
    path: AppRoutes.cashControl,
    parentNavigatorKey: root,
    // A notification opens one tab and one day; the key makes the open screen follow another link.
    builder: (_, state) {
      final query = state.uri.queryParameters;
      return CashControlScreen(
        key: ValueKey(state.uri),
        initialTab: CashTab.values.asNameMap()[query['tab']],
        initialPeriod: FinancePeriod.fromLink(
          from: query['from'],
          to: query['to'],
        ),
      );
    },
  ),
  GoRoute(
    path: AppRoutes.debtWriteOffs,
    parentNavigatorKey: root,
    builder: (_, _) => const DebtWriteOffsScreen(),
  ),
  GoRoute(
    path: AppRoutes.mentors,
    parentNavigatorKey: root,
    builder: (_, _) => const MentorsScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => MentorScreen(
          mentorId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.employees,
    parentNavigatorKey: root,
    builder: (_, _) => const EmployeesScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => EmployeeScreen(
          employeeId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.salary,
    parentNavigatorKey: root,
    builder: (_, _) => const SalaryMonthScreen(),
    routes: [
      GoRoute(
        path: 'records/:id',
        parentNavigatorKey: root,
        builder: (_, state) => SalaryRecordScreen(
          recordId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.timesheet,
    parentNavigatorKey: root,
    builder: (_, _) => const TimesheetScreen(),
    routes: [
      GoRoute(
        path: ':kind/:id',
        parentNavigatorKey: root,
        builder: (_, state) => TimesheetPersonScreen(
          isMentor: state.pathParameters['kind'] == 'mentor',
          personId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.reports,
    parentNavigatorKey: root,
    builder: (_, _) => const ReportsScreen(),
    routes: [
      // Before ':key', so these two are never read as a report's key.
      GoRoute(
        path: 'analytics',
        parentNavigatorKey: root,
        builder: (_, _) => const ReportAnalyticsScreen(),
      ),
      GoRoute(
        path: 'attention',
        parentNavigatorKey: root,
        builder: (_, _) => const ReportAttentionScreen(),
      ),
      GoRoute(
        path: ':key',
        parentNavigatorKey: root,
        builder: (_, state) {
          final key = state.pathParameters['key'] ?? '';
          final extra = state.extra;
          return ReportScreen(
            link: extra is ReportLink && extra.reportKey == key
                ? extra
                : ReportLink(key),
          );
        },
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.courses,
    parentNavigatorKey: root,
    builder: (_, _) => const CoursesScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => CourseScreen(
          courseId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.classrooms,
    parentNavigatorKey: root,
    builder: (_, _) => const ClassroomsScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => ClassroomScreen(
          classroomId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.subjects,
    parentNavigatorKey: root,
    builder: (_, _) => const SubjectsScreen(),
  ),
  GoRoute(
    path: AppRoutes.unmarkedLessons,
    parentNavigatorKey: root,
    builder: (_, _) => const UnmarkedLessonsScreen(),
  ),
  GoRoute(
    path: AppRoutes.dashboardFinance,
    parentNavigatorKey: root,
    builder: (_, _) => const DashboardFinanceScreen(),
  ),
  GoRoute(
    path: AppRoutes.dashboardTrends,
    parentNavigatorKey: root,
    builder: (_, _) => const DashboardTrendsScreen(),
  ),
  GoRoute(
    path: AppRoutes.dashboardJournal,
    parentNavigatorKey: root,
    builder: (_, _) => const DashboardJournalScreen(),
  ),
  GoRoute(
    path: AppRoutes.dashboardLessons,
    parentNavigatorKey: root,
    builder: (_, _) => const DashboardLessonsScreen(),
  ),
  GoRoute(
    path: AppRoutes.dashboardSchedule,
    parentNavigatorKey: root,
    builder: (_, _) => const DashboardScheduleScreen(),
  ),
  GoRoute(
    path: AppRoutes.clusters,
    parentNavigatorKey: root,
    builder: (_, _) => const ClustersScreen(),
    routes: [
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => ClusterScreen(
          clusterId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  // The mentor's cluster groups live in the shell (`/cluster-groups`); the staff's on these
  // paths, where the router also sends the web's `/cluster-groups/...` links for them.
  GoRoute(
    path: AppRoutes.cohorts,
    parentNavigatorKey: root,
    builder: (_, _) => const StaffClusterGroupsScreen(),
    routes: [
      GoRoute(
        path: 'create',
        parentNavigatorKey: root,
        builder: (_, state) => ClusterGroupCreateScreen(
          clusterId: int.tryParse(state.uri.queryParameters['clusterId'] ?? ''),
        ),
      ),
      GoRoute(
        path: ':id',
        parentNavigatorKey: root,
        builder: (_, state) => ClusterGroupScreen(
          clusterGroupId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
    ],
  ),
  ...staffSettingsRoutes(root),
  ...staffWorkRoutes(root),
];
