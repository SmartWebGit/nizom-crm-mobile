import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_finance_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_journal_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_lessons_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_schedule_screen.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/screens/dashboard_trends_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'dashboard_fixtures.dart';

final _l10n = AppLocalizationsRu();

const _answers = {
  '/Transaction/chart-data': moneyDaysBody,
  '/Dashboard/payment-debt-status': paymentStatusBody,
  '/Course/income-stats': courseIncomeBody,
  '/Dashboard/monthly-trends': trendsBody,
  '/Dashboard/daily-group-attendance': groupAttendanceBody,
  '/Course/simple': coursesBody,
  '/Dashboard/today-lessons': dayLessonsBody,
  '/Schedule/timeline': timelineBody,
};

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Widget screen, {
  Role role = Role.manager,
}) async {
  final adapter = FakeHttpAdapter((options) async {
    final body = _answers[options.path];
    return body == null
        ? jsonBody({'statusCode': 404}, statusCode: 404)
        : jsonBody(body);
  });
  await tester.binding.setSurfaceSize(const Size(400, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    screen,
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(role),
      centerIdFilterProvider.overrideWithValue(null),
    ],
  );
  return adapter;
}

void main() {
  testWidgets('finance: money by day, the month paid and owed, courses', (
    tester,
  ) async {
    final adapter = await _pump(tester, const DashboardFinanceScreen());

    expect(
      adapter.requests.map((r) => r.path),
      containsAll([
        '/Transaction/chart-data',
        '/Dashboard/payment-debt-status',
        '/Course/income-stats',
      ]),
    );
    expect(find.text(_l10n.dashboardMoneyByDay), findsOneWidget);
    expect(find.text('75 %'), findsOneWidget);
    expect(find.text(formatTjs(5000)), findsWidgets);
    expect(find.text('30 / 40'), findsOneWidget);
    expect(find.text('Английский'), findsOneWidget);
    expect(find.text(_l10n.dashboardCluster), findsOneWidget);
    expect(find.text(_l10n.dashboardNetIncome), findsOneWidget);
  });

  testWidgets('trends: income and expense by month, then attendance', (
    tester,
  ) async {
    await _pump(tester, const DashboardTrendsScreen());

    expect(
      find.text('${formatTjs(18000)} / ${formatTjs(9000)}'),
      findsOneWidget,
    );
    expect(find.textContaining(_l10n.dashboardMonthSoFar('')), findsOneWidget);

    await tester.tap(find.text(_l10n.dashboardTrendAttendance));
    await tester.pumpAndSettle();
    expect(find.text('91 %'), findsOneWidget);
    expect(find.text('88 %'), findsOneWidget);
  });

  testWidgets('trends: the legend tells an Admin the expenses are without '
      'salaries', (tester) async {
    final note = find.textContaining(_l10n.dashboardExpenseNoSalary);
    await _pump(tester, const DashboardTrendsScreen());
    expect(note, findsNothing, reason: 'a manager sees the salaries');

    await _pump(tester, const DashboardTrendsScreen(), role: Role.admin);
    expect(note, findsOneWidget);
    await tester.tap(find.text(_l10n.dashboardTrendAttendance));
    await tester.pumpAndSettle();
    expect(note, findsNothing, reason: 'only money has expenses');
  });

  testWidgets('journal: the groups of the day and who did not come', (
    tester,
  ) async {
    final adapter = await _pump(tester, const DashboardJournalScreen());

    expect(
      adapter.requests.any(
        (r) => r.path == '/Dashboard/daily-group-attendance',
      ),
      isTrue,
    );
    expect(find.text('Англ A1'), findsOneWidget);
    expect(find.text('Сино Раҳимова'), findsOneWidget);
    expect(find.text(_l10n.dashboardAbsentInARow(3)), findsOneWidget);
    expect(find.text(_l10n.reportsExcel), findsOneWidget);
  });

  testWidgets('topics: the lessons with their state and the stand-in', (
    tester,
  ) async {
    await _pump(tester, const DashboardLessonsScreen());

    expect(find.text('Англ A1'), findsOneWidget);
    expect(find.text(_l10n.deskLessonBothMissing), findsOneWidget);
    expect(find.text(_l10n.deskLessonFilled), findsWidgets);
    expect(
      find.textContaining('Шамсиддин Каримов ← Нилуфар Саидова'),
      findsOneWidget,
    );
  });

  testWidgets('rooms: figures, lessons by room, overlaps and a free room', (
    tester,
  ) async {
    await _pump(tester, const DashboardScheduleScreen());

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Физика 9'), findsOneWidget);
    expect(find.text(_l10n.dashboardConflict), findsOneWidget);
    expect(find.textContaining('Химия 8'), findsOneWidget);
    expect(find.textContaining(_l10n.dashboardSeats(12)), findsOneWidget);
    expect(find.text(_l10n.dashboardRoomFree), findsOneWidget);
  });
}
