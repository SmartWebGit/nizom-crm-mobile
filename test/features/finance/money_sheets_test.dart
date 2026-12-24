import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_anomaly_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attending_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_correction_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_expense_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_row_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_operation_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_phone_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_link_tile.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/student_top_up_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/routed_app.dart';

final _l10n = AppLocalizationsRu();

/// Opens a sheet from a screen with a router, for [role]. The server has nothing: a receipt or a
/// history that is asked for shows its own error or emptiness.
Future<(FakeHttpAdapter, List<OpenedRoute>)> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Role role = Role.manager,
}) async {
  final adapter = FakeHttpAdapter(
    (request) async => request.path.startsWith('/Audit')
        ? jsonBody({'totalRecords': 0, 'data': <Object>[]})
        : jsonBody({'statusCode': 404}, statusCode: 404),
  );
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final opened = await pumpRoutedApp(
    tester,
    Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('open')),
    ),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (adapter, opened);
}

Iterable<String> _paths(FakeHttpAdapter adapter) => [
  for (final request in adapter.requests) request.path,
];

void main() {
  group('an operation of the cash desk', () {
    final operation = CashOperation(
      accountLogId: 900,
      type: 'TopUp',
      amount: 500,
      paymentMethod: PaymentMethod.cash,
      createdAt: DateTime.utc(2026, 12, 10, 5),
      cashierName: 'Касса Один',
      studentId: 52,
      studentName: 'Фаридун Эшонов',
      note: 'За декабрь',
      clientNotified: false,
    );

    testWidgets('tells what to check and leads to the student', (tester) async {
      final (_, opened) = await _open(
        tester,
        (context) => CashOperationSheet.show(context, operation),
      );

      for (final text in [
        '+${formatTjs(500)}',
        _l10n.walletCashier('Касса Один'),
        'За декабрь',
        _l10n.cashNoReceipt,
        _l10n.cashNoSms,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }

      await tester.tap(find.text('Фаридун Эшонов'));
      await tester.pumpAndSettle();
      expect(find.byType(CashOperationSheet), findsNothing);
      expect(opened.single.location, AppRoutes.studentCard(52));
    });

    testWidgets('its history takes the place of the sheet', (tester) async {
      final (adapter, _) = await _open(
        tester,
        (context) => CashOperationSheet.show(context, operation),
      );

      await tester.tap(find.text(_l10n.auditTitle));
      await tester.pumpAndSettle();
      expect(find.byType(CashOperationSheet), findsNothing);
      expect(find.byType(AuditHistorySheet), findsOneWidget);
      expect(_paths(adapter), ['/Audit/AccountLog/900']);
    });
  });

  testWidgets('a cancellation shows what was cancelled; that receipt loads '
      'only when it is unfolded', (tester) async {
    final (adapter, _) = await _open(
      tester,
      (context) => CashCorrectionSheet.show(
        context,
        CashCorrection.fromJson(const {
          'accountLogId': 901,
          'kind': 0,
          'amount': -500,
          'performedByName': 'Мадина Саидова',
          'reason': 'Ошибка кассира',
          'original': {
            'type': 'TopUp',
            'amount': 500,
            'createdAt': '2026-12-10T05:00:00Z',
            'cashierName': 'Касса Один',
            'receiptCode': 'abc123',
          },
        }),
      ),
    );

    expect(find.text('Ошибка кассира'), findsOneWidget);
    expect(find.text(_l10n.cashCorrectionOriginal), findsOneWidget);
    expect(_paths(adapter), isEmpty);

    await tester.tap(
      find.text('${_l10n.walletOperationTopUp} · ${formatTjs(500)}'),
    );
    await tester.pumpAndSettle();
    expect(_paths(adapter).single, contains('abc123'));
  });

  testWidgets('a wrong charge lists the charges of its period and opens the '
      'cluster group', (tester) async {
    final (_, opened) = await _open(
      tester,
      (context) => CashAnomalySheet.show(
        context,
        ChargeAnomaly.fromJson(const {
          'kind': 0,
          'studentId': 52,
          'studentName': 'Фаридун Эшонов',
          'clusterGroupId': 9,
          'groupName': 'Кластер 5',
          'periodStart': '2026-12-01',
          'periodEnd': '2027-01-01',
          'cycleAmount': 69,
          'exactCycleAmount': 69.23,
          'chargedAmount': 138,
          'charges': [
            {'type': 'MonthlyCharge', 'amount': -69, 'receiptCode': 'a1'},
            {'type': 'MonthlyCharge', 'amount': -69},
          ],
        }),
      ),
    );

    expect(find.text(_l10n.cashAnomalyExact(formatTjs(69.23))), findsOneWidget);
    expect(find.text(_l10n.cashAnomalyCharges), findsOneWidget);
    expect(
      find.textContaining(' · ${formatTjs(69)}'),
      findsNWidgets(2),
      reason: 'both charges',
    );

    await tester.tap(find.text('Кластер 5'));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.cohort(9));
  });

  testWidgets('who attends and does not pay: "Take the payment" opens the '
      'form in place of the sheet', (tester) async {
    await _open(
      tester,
      (context) => CashAttendingSheet.show(
        context,
        const AttendingNotPaying(
          studentId: 52,
          studentName: 'Фаридун Эшонов',
          groupId: 46,
          groupName: 'English A1',
          attendedLessons: 6,
          unpaidLessons: 4,
          overdueAmount: 300,
        ),
      ),
    );
    expect(find.text('English A1'), findsOneWidget);

    await tester.tap(find.text(_l10n.topUpTitle));
    await tester.pumpAndSettle();
    expect(find.byType(CashAttendingSheet), findsNothing);
    expect(find.byType(StudentTopUpSheet), findsOneWidget);
  });

  testWidgets('a card closed to the role: the row only tells the name', (
    tester,
  ) async {
    final (_, opened) = await _open(
      tester,
      (context) => showCashFlowRowSheet(
        context,
        CashFlowRow.fromJson(const {
          'id': 78,
          'fullName': 'Рустам Назаров',
          'amount': -900,
          'typeKey': 'Salary',
          'recipientType': 'Employee',
          'recipientId': 12,
        }),
      ),
      role: Role.mentor,
    );
    final row = find.byType(MoneyLinkTile);
    expect(
      find.descendant(of: row, matching: find.text('Рустам Назаров')),
      findsOneWidget,
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(CashFlowRowSheet), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('a suspicious number has a row for each student it is on', (
    tester,
  ) async {
    final (_, opened) = await _open(
      tester,
      (context) => CashPhoneSheet.show(
        context,
        SuspiciousPhone.fromJson(const {
          'phone': '992900000000',
          'reason': 1,
          'students': [
            {'studentId': 7, 'studentName': 'Рахимов Фируз'},
            {
              'studentId': 8,
              'studentName': 'Рахимова Зарина',
              'isGuardianPhone': true,
            },
          ],
        }),
      ),
    );
    expect(find.text(formatPhone('992900000000')), findsOneWidget);
    expect(find.text(_l10n.cashPhoneGuardian), findsOneWidget);

    await tester.tap(find.text('Рахимова Зарина'));
    await tester.pumpAndSettle();
    expect(opened.single.location, AppRoutes.studentCard(8));
  });

  testWidgets('an expense: money out, and its history', (tester) async {
    final (adapter, _) = await _open(
      tester,
      (context) => CashExpenseSheet.show(
        context,
        CashExpense.fromJson(const {
          'transactionId': 5,
          'amount': 300,
          'category': 1,
          'description': 'Маркеры',
          'receiptPrinted': false,
        }),
      ),
    );
    expect(find.text('−${formatTjs(300)}'), findsOneWidget);
    await tester.tap(find.text(_l10n.auditTitle));
    await tester.pumpAndSettle();
    expect(_paths(adapter), ['/Audit/Transaction/5']);
  });

  group('a line of the income or expenses', () {
    // A salary: its card is the mentor's, its history the payroll record's, not the line's id.
    final salary = CashFlowRow.fromJson(const {
      'id': 77,
      'fullName': 'Рустам Назаров',
      'amount': -1200,
      'typeKey': 'Salary',
      'recipientType': 'Mentor',
      'recipientId': 12,
      'auditEntityType': 'PayrollRecord',
      'auditEntityId': 31,
    });

    testWidgets('leads to the mentor and reads the history of its own record', (
      tester,
    ) async {
      final (adapter, _) = await _open(
        tester,
        (context) => showCashFlowRowSheet(context, salary),
      );
      expect(find.text(_l10n.salaryRowMentorCard), findsOneWidget);
      await tester.tap(find.text(_l10n.auditTitle));
      await tester.pumpAndSettle();
      expect(_paths(adapter), ['/Audit/PayrollRecord/31']);
    });

    testWidgets('an Admin has no history here', (tester) async {
      await _open(
        tester,
        (context) => showCashFlowRowSheet(context, salary),
        role: Role.admin,
      );
      expect(find.byType(MoneyDetailsSheet), findsOneWidget);
      expect(find.text(_l10n.auditTitle), findsNothing);
    });

    testWidgets("a student's payment names the groups they study in", (
      tester,
    ) async {
      final (_, opened) = await _open(
        tester,
        (context) => showCashFlowRowSheet(
          context,
          CashFlowRow.fromJson(const {
            'id': 11,
            'studentId': 52,
            'fullName': 'Фаридун Эшонов',
            'amount': 500,
            'typeKey': 'TopUp',
            'groups': [
              {'id': 46, 'name': 'English A1', 'type': 'Group'},
              {'id': 9, 'name': 'Кластер 5', 'type': 'ClusterGroup'},
            ],
          }),
        ),
      );
      expect(
        find.text(_l10n.cashStudentGroup),
        findsNWidgets(2),
        reason: 'where they study, not what the money was for',
      );
      expect(find.text(_l10n.auditTitle), findsNothing, reason: 'no record');
      await tester.tap(find.text('English A1'));
      await tester.pumpAndSettle();
      expect(opened.single.location, '${AppRoutes.groups}/46');
    });
  });

  group('a wallet operation', () {
    const log = WalletLog(
      id: 900,
      amount: 500,
      operation: WalletOperation.topUp,
      isReversed: false,
    );

    testWidgets('the staff read its history', (tester) async {
      final (adapter, _) = await _open(
        tester,
        (context) => showWalletLogSheet(context, log, studentId: 52),
      );
      await tester.tap(find.text(_l10n.auditTitle));
      await tester.pumpAndSettle();
      expect(_paths(adapter), ['/Audit/AccountLog/900']);
    });

    testWidgets('a student sees only the operation', (tester) async {
      await _open(
        tester,
        // As if the screen named the wallet's owner: the role alone must be enough.
        (context) => showWalletLogSheet(context, log, studentId: 52),
        role: Role.student,
      );
      expect(find.byType(WalletLogDetails), findsOneWidget);
      expect(find.text(_l10n.auditTitle), findsNothing);
      expect(find.text(_l10n.reverseTitle), findsNothing);
    });
  });
}
