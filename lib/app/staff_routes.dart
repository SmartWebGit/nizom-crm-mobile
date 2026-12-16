import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/audit_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/export_logs_screen.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/screens/login_log_screen.dart';
import 'package:nizom_crm_mobile/features/candidates/presentation/screens/candidates_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/debtors_screen.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/screens/upcoming_payments_screen.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/screens/employee_screen.dart';
import 'package:nizom_crm_mobile/features/employees/presentation/screens/employees_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_control_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_flow_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/daily_cash_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/debt_write_offs_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/monthly_report_screen.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentor_screen.dart';
import 'package:nizom_crm_mobile/features/mentors/presentation/screens/mentors_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_month_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/screens/printers_screen.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_campaign_draft.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_campaign_new_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_templates_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_person_screen.dart';
import 'package:nizom_crm_mobile/features/timesheet/presentation/screens/timesheet_screen.dart';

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
    builder: (_, _) => const CashControlScreen(),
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
    path: AppRoutes.smsTemplates,
    parentNavigatorKey: root,
    builder: (_, _) => const SmsTemplatesScreen(),
  ),
  GoRoute(
    path: AppRoutes.sms,
    parentNavigatorKey: root,
    builder: (_, _) => const SmsScreen(),
    routes: [
      GoRoute(
        path: 'new',
        parentNavigatorKey: root,
        builder: (_, state) => SmsCampaignNewScreen(
          initial: state.extra is SmsCampaignDraft
              ? state.extra! as SmsCampaignDraft
              : null,
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.notificationSettings,
    parentNavigatorKey: root,
    builder: (_, _) => const NotificationSettingsScreen(),
  ),
  GoRoute(
    path: AppRoutes.printers,
    parentNavigatorKey: root,
    builder: (_, _) => const PrintersScreen(),
  ),
  GoRoute(
    path: AppRoutes.audit,
    parentNavigatorKey: root,
    builder: (_, _) => const AuditScreen(),
  ),
  GoRoute(
    path: AppRoutes.exportLogs,
    parentNavigatorKey: root,
    builder: (_, _) => const ExportLogsScreen(),
  ),
  GoRoute(
    path: AppRoutes.loginLog,
    parentNavigatorKey: root,
    builder: (_, _) => const LoginLogScreen(),
  ),
];
