import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_control_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_flow_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/daily_cash_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/debt_write_offs_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/monthly_report_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_month_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';

/// The branch's money: income and expenses, the day and the month, the cash control, the written off
/// debts and the salaries. Same rules as [staffScreenRoutes]: each covers the whole app and comes
/// back with "‹".
List<RouteBase> staffFinanceRoutes(GlobalKey<NavigatorState> root) => [
  GoRoute(
    path: AppRoutes.financeIncome,
    parentNavigatorKey: root,
    builder: (_, state) => CashFlowScreen(
      key: ValueKey(state.uri),
      type: CashFlowType.income,
      initialPeriod: FinancePeriod.fromLink(
        from: state.uri.queryParameters['from'],
        to: state.uri.queryParameters['to'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.financeExpenses,
    parentNavigatorKey: root,
    builder: (_, state) => CashFlowScreen(
      key: ValueKey(state.uri),
      type: CashFlowType.expense,
      initialPeriod: FinancePeriod.fromLink(
        from: state.uri.queryParameters['from'],
        to: state.uri.queryParameters['to'],
      ),
    ),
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
    // A money screen opens it for its own days (`AppRoutes.debtWriteOffsOf`).
    builder: (_, state) => DebtWriteOffsScreen(
      key: ValueKey(state.uri),
      initialPeriod: FinancePeriod.fromLink(
        from: state.uri.queryParameters['from'],
        to: state.uri.queryParameters['to'],
      ),
    ),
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
];
