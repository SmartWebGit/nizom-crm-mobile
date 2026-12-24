import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_flow_screen.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/written_off_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

// `PaginationResponse<CashFlowReportDto>`: the paging on top, the totals and the page's lines in
// `data` (`nizom-docs/api/finance-daily-report.md`).
const _report = {
  'statusCode': 200,
  'pageNumber': 1,
  'pageSize': 20,
  'totalPages': 1,
  'totalRecords': 2,
  'data': {
    'from': '2026-12-01',
    'to': '2026-12-12',
    'totalAmount': 1500,
    'cashAmount': 1000,
    'onlineAmount': 500,
    'count': 2,
    'transactions': [
      {
        'id': 11,
        'studentId': 52,
        'fullName': 'Фаридун Эшонов',
        'amount': 1000,
        'typeKey': 'TopUp',
        'paymentMethod': 0,
        'createdAt': '2026-12-10T05:00:00Z',
        'isReversed': false,
      },
      {
        'id': 12,
        'amount': 500,
        'typeKey': 'ManualIncome',
        'category': 2,
        'paymentMethod': 3,
        'createdAt': '2026-12-11T05:00:00Z',
        'isReversed': false,
      },
    ],
  },
};

Future<FakeHttpAdapter> _pump(WidgetTester tester, {required Role role}) async {
  final adapter = FakeHttpAdapter((_) async => jsonBody(_report));
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    const CashFlowScreen(type: CashFlowType.income),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  return adapter;
}

/// The report of an Admin (`salary-visibility.md`) next to two forgiven debts.
Future<(FakeHttpAdapter, List<OpenedRoute>)> _pumpWithWriteOffs(
  WidgetTester tester,
  CashFlowType type,
) async {
  final adapter = FakeHttpAdapter(
    (request) async => jsonBody(
      request.path == '/DebtWriteOffs'
          ? const {
              'pageNumber': 1,
              'pageSize': 200,
              'totalPages': 1,
              'totalRecords': 2,
              'data': [
                {'id': 7, 'studentName': 'Фаридун Эшонов', 'amount': 69},
                {'id': 8, 'studentName': 'Зарина Каримова', 'amount': 300},
              ],
            }
          : {
              ..._report,
              'data': {
                ..._report['data']! as Map<String, Object>,
                'salaryExcluded': true,
                'expenseTitle': 'Расходы без зарплаты',
              },
            },
    ),
  );
  await tester.binding.setSurfaceSize(const Size(400, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final opened = await pumpRoutedApp(
    tester,
    CashFlowScreen(type: type),
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(Role.admin),
    ],
  );
  return (adapter, opened);
}

void main() {
  testWidgets('the month of income: totals on top, the lines, "+" to book', (
    tester,
  ) async {
    final adapter = await _pump(tester, role: Role.manager);

    final query = adapter.requests.first.queryParameters;
    expect(adapter.requests.first.path, '/Transaction/report');
    expect(query['type'], 1);
    expect(query['pageNumber'], 1);
    expect(query.containsKey('paymentMethod'), isFalse);
    expect(query['from'], endsWith('-01'));

    expect(find.text(_l10n.cashTotal), findsOneWidget);
    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text(_l10n.txCategoryGrant), findsOneWidget);
    expect(find.textContaining(formatTjs(1500)), findsWidgets);
    expect(find.byTooltip(_l10n.txCreateIncome), findsOneWidget);
  });

  testWidgets('"Online" asks for every method that is not cash', (
    tester,
  ) async {
    final adapter = await _pump(tester, role: Role.manager);

    await tester.tap(find.text(_l10n.cashMethodTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.cashMethodOnline).last);
    await tester.pumpAndSettle();

    final query = adapter.requests.last.queryParameters;
    expect(query['paymentMethod'], [1, 2, 3, 4]);
    expect(query.containsKey('unknownPaymentMethod'), isFalse);
  });

  testWidgets('sums of the old filter never stand over a failed new one', (
    tester,
  ) async {
    var failing = false;
    final adapter = FakeHttpAdapter(
      (_) async => failing
          ? jsonBody({'statusCode': 500}, statusCode: 500)
          : jsonBody(_report),
    );
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const CashFlowScreen(type: CashFlowType.income),
      scaffold: false,
      overrides: [
        dioProvider.overrideWithValue(fakeDio(adapter)),
        isReadOnlyProvider.overrideWithValue(false),
        currentRoleProvider.overrideWithValue(Role.manager),
      ],
    );
    expect(find.text(_l10n.cashTotal), findsOneWidget);

    failing = true;
    await tester.tap(find.text(_l10n.cashMethodTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.paymentMethodCash).last);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.cashTotal), findsNothing);
  });

  testWidgets('the switch turns to the expenses of the same period', (
    tester,
  ) async {
    final adapter = await _pump(tester, role: Role.manager);
    await tester.tap(find.text(_l10n.periodThisMonth));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.periodLastMonth).last);
    await tester.pumpAndSettle();
    final income = adapter.requests.last.queryParameters;

    await tester.tap(find.text(_l10n.financeExpensesTitle));
    await tester.pumpAndSettle();

    final expense = adapter.requests.last.queryParameters;
    expect(expense['type'], isNot(income['type']));
    expect(expense['from'], income['from']);
    expect(expense['to'], income['to']);
    expect(find.byTooltip(_l10n.txCreateExpense), findsOneWidget);
    expect(find.byTooltip(_l10n.txCreateIncome), findsNothing);

    // Back: the income keeps the lines it had.
    final before = adapter.requests.length;
    await tester.tap(find.text(_l10n.financeIncomeTitle));
    await tester.pumpAndSettle();
    expect(find.byTooltip(_l10n.txCreateIncome), findsOneWidget);
    expect(adapter.requests.length, greaterThanOrEqualTo(before));
  });

  testWidgets('the debts forgiven in the period stand under the income totals '
      'and open their journal for the same days', (tester) async {
    final (adapter, opened) = await _pumpWithWriteOffs(
      tester,
      CashFlowType.income,
    );
    final asked = adapter.requests
        .firstWhere((r) => r.path == '/DebtWriteOffs')
        .queryParameters;
    final income = adapter.requests
        .firstWhere((r) => r.path == '/Transaction/report')
        .queryParameters;
    expect(asked['from'], income['from']);
    expect(asked['to'], income['to']);

    final row = find.byType(WrittenOffTile);
    expect(find.text('${_l10n.writtenOffTitle} · 2'), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text(formatTjs(369))),
      findsOneWidget,
    );

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(
      opened.single.location,
      '${AppRoutes.debtWriteOffs}?from=${asked['from']}&to=${asked['to']}',
    );
  });

  testWidgets('expenses have no forgiven debts; without the salaries (an '
      "Admin's) their total goes by the server's name", (tester) async {
    final (adapter, _) = await _pumpWithWriteOffs(tester, CashFlowType.expense);
    expect(adapter.requests.where((r) => r.path == '/DebtWriteOffs'), isEmpty);
    expect(find.byType(WrittenOffTile), findsNothing);
    expect(find.text('Расходы без зарплаты'), findsOneWidget);
    expect(find.text(_l10n.cashTotal), findsNothing);
  });

  testWidgets('a mentor cannot book money here', (tester) async {
    await _pump(tester, role: Role.mentor);
    expect(find.byTooltip(_l10n.txCreateIncome), findsNothing);
  });
}
