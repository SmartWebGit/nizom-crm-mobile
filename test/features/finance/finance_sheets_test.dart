import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/network/idempotency.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/debt_write_off_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/transaction_create_sheet.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/features/students/presentation/widgets/withdraw_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// Pumps a button that opens [open], with a fake server answering [answer] and [role] signed in,
/// then opens it.
Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Role role = Role.manager,
  bool readOnly = false,
  int statusCode = 200,
  Map<String, Object?> answer = const {'statusCode': 200},
}) async {
  final adapter = FakeHttpAdapter(
    (_) async => jsonBody(answer, statusCode: statusCode),
  );
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('open')),
    ),
    overrides: <Override>[
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(readOnly),
      currentRoleProvider.overrideWithValue(role),
    ],
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return adapter;
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find.descendant(
      of: find
          .ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) => w is Column),
          )
          .first,
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pump();
}

void main() {
  group('a manual income or expense', () {
    testWidgets('needs a category, then goes with the day, the method and a '
        'key', (tester) async {
      final adapter = await _open(
        tester,
        (context) => TransactionCreateSheet.show(context, CashFlowType.income),
      );
      final played = recordSounds();

      await _type(tester, _l10n.topUpAmountLabel, '1 500');
      await tester.tap(
        find.text('${_l10n.txSaveIncome} · ${_l10n.paymentMethodCash}'),
      );
      await tester.pumpAndSettle();
      // The hint and the error say the same: "pick a category".
      expect(find.text(_l10n.txCategoryMissing), findsNWidgets(2));
      expect(adapter.requests, isEmpty);

      await tester.tap(find.byType(AppSelect<TransactionCategory>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.txCategoryGrant));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('${_l10n.txSaveIncome} · ${_l10n.paymentMethodCash}'),
      );
      await tester.pumpAndSettle();

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/Transaction');
      final now = dushanbeNow();
      expect(request.data, {
        'type': 1,
        'category': 2,
        'amount': 1500,
        'transactionDate': formatApiDate(
          DateTime(now.year, now.month, now.day),
        ),
        'paymentMethod': 0,
      });
      expect(request.headers[idempotencyHeader], isNotEmpty);
      expect(find.text(_l10n.txIncomeBooked(formatTjs(1500))), findsOneWidget);
      expect(find.byType(TransactionCreateSheet), findsNothing);
      expect(played.last, AppSound.moneyIn);
    });

    testWidgets('an expense offers only expense categories and sounds as '
        'money that left', (tester) async {
      await _open(
        tester,
        (context) => TransactionCreateSheet.show(context, CashFlowType.expense),
      );

      await tester.tap(find.byType(AppSelect<TransactionCategory>));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.txCategoryRent), findsOneWidget);
      expect(find.text(_l10n.txCategoryGrant), findsNothing);

      await tester.tap(find.text(_l10n.txCategoryRent));
      await tester.pumpAndSettle();
      await _type(tester, _l10n.topUpAmountLabel, '1 500');
      final played = recordSounds();
      await tester.tap(
        find.text('${_l10n.txSaveExpense} · ${_l10n.paymentMethodCash}'),
      );
      await tester.pumpAndSettle();
      expect(find.text(_l10n.txExpenseBooked(formatTjs(1500))), findsOneWidget);
      expect(played, [AppSound.moneyOut]);
    });
  });

  group('money back from the wallet', () {
    testWidgets('not more than the wallet holds', (tester) async {
      final adapter = await _open(
        tester,
        (context) => WithdrawSheet.show(
          context,
          studentId: 52,
          studentName: 'Фаридун Эшонов',
          accountCode: '674894',
          balance: 400,
        ),
      );

      await _type(tester, _l10n.topUpAmountLabel, '500');
      await _type(tester, _l10n.reverseReasonLabel, 'Ученик уходит');
      await tester.tap(find.text(_l10n.withdrawTitle).last);
      await tester.pumpAndSettle();

      expect(
        find.text(_l10n.withdrawMoreThanBalance(formatTjs(400))),
        findsOneWidget,
      );
      expect(adapter.requests, isEmpty);
    });

    testWidgets('sends the reason and the method with a key', (tester) async {
      final adapter = await _open(
        tester,
        (context) => WithdrawSheet.show(
          context,
          studentId: 52,
          studentName: 'Фаридун Эшонов',
          accountCode: '674894',
          balance: 400,
        ),
        answer: {
          'statusCode': 200,
          'data': {'accountCode': '674894', 'balance': 100, 'isActive': true},
        },
      );

      await _type(tester, _l10n.topUpAmountLabel, '300');
      await _type(tester, _l10n.reverseReasonLabel, 'Ученик уходит');
      final played = recordSounds();
      await tester.tap(
        find.text('${_l10n.withdrawSubmit(formatTjs(300))} · Наличными'),
      );
      await tester.pumpAndSettle();
      expect(played, [AppSound.moneyOut]);

      final request = adapter.requests.firstWhere(
        (r) => r.path == '/StudentAccounts/withdraw',
      );
      expect(request.data, {
        'accountCode': '674894',
        'amount': 300,
        'reason': 'Ученик уходит',
        'method': 'cash',
      });
      expect(request.headers[idempotencyHeader], isNotEmpty);
      expect(
        find.text(_l10n.withdrawDone(formatTjs(300), formatTjs(100))),
        findsOneWidget,
      );
    });
  });

  group('cancelling a wallet operation', () {
    const log = WalletLog(
      id: 905,
      amount: 500,
      operation: WalletOperation.topUp,
      isReversed: false,
    );

    testWidgets('the manager cancels with a reason', (tester) async {
      final adapter = await _open(
        tester,
        (context) => showWalletLogSheet(context, log, studentId: 52),
      );

      await tester.tap(find.text(_l10n.reverseTitle));
      await tester.pumpAndSettle();
      await _type(tester, _l10n.reverseReasonLabel, 'Ошибка кассира');
      await tester.tap(find.text(_l10n.reverseSubmit).last);
      await tester.pumpAndSettle();

      final request = adapter.requests.firstWhere(
        (r) => r.path == '/StudentAccounts/antigravity',
      );
      expect(request.data, {
        'originalTransactionId': 905,
        'managerReason': 'Ошибка кассира',
      });
      expect(request.headers[idempotencyHeader], isNotEmpty);
      expect(find.text(_l10n.reverseDone), findsOneWidget);
    });

    testWidgets('a student sees the operation without the cancel button', (
      tester,
    ) async {
      await _open(
        tester,
        (context) => showWalletLogSheet(context, log, studentId: 52),
        role: Role.student,
      );
      expect(find.text(_l10n.reverseTitle), findsNothing);
    });

    testWidgets('a cancelled operation cannot be cancelled again', (
      tester,
    ) async {
      await _open(
        tester,
        (context) => showWalletLogSheet(
          context,
          log.copyWith(isReversed: true),
          studentId: 52,
        ),
      );
      expect(find.text(_l10n.reverseTitle), findsNothing);
    });
  });

  group('forgiving a debt', () {
    final debt = StudentPaymentItem.fromJson(const {
      'groupName': 'English A1',
      'year': 2026,
      'month': 11,
      'balance': 300,
      'cycleId': 77,
      'canWriteOff': true,
    });

    testWidgets('the only month is picked; the reason goes to the server', (
      tester,
    ) async {
      final adapter = await _open(
        tester,
        (context) => DebtWriteOffSheet.show(
          context,
          studentId: 52,
          studentName: 'Фаридун Эшонов',
          debts: [debt],
        ),
      );

      await tester.tap(find.text(_l10n.writeOffSubmit));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reasonTooShort(5)), findsOneWidget);
      expect(adapter.requests, isEmpty);

      await _type(tester, _l10n.reverseReasonLabel, 'Перешёл в другую группу');
      await tester.tap(find.text(_l10n.writeOffSubmit));
      await tester.pumpAndSettle();

      final request = adapter.requests.firstWhere(
        (r) => r.path == '/DebtWriteOffs',
      );
      expect(request.method, 'POST');
      expect(request.data, {
        'cycleId': 77,
        'reason': 'Перешёл в другую группу',
      });
      expect(find.text(_l10n.writeOffDone), findsOneWidget);
    });

    testWidgets('a cluster month is sent as clusterCycleId', (tester) async {
      final adapter = await _open(
        tester,
        (context) => DebtWriteOffSheet.show(
          context,
          studentId: 52,
          studentName: 'Фаридун Эшонов',
          debts: [debt.copyWith(cycleId: null, clusterCycleId: 12)],
        ),
      );

      await _type(tester, _l10n.reverseReasonLabel, 'Перешёл в другую группу');
      await tester.tap(find.text(_l10n.writeOffSubmit));
      await tester.pumpAndSettle();

      final request = adapter.requests.firstWhere(
        (r) => r.path == '/DebtWriteOffs',
      );
      expect(request.data, {
        'clusterCycleId': 12,
        'reason': 'Перешёл в другую группу',
      });
    });

    test('only months the server lets forgive are offered', () {
      final paid = debt.copyWith(canWriteOff: false);
      final noCycle = debt.copyWith(cycleId: null);
      expect(
        writableOffDebts(
          StudentPaymentSummary(
            previousDebtItems: [noCycle],
            items: [debt, paid],
          ),
        ),
        [debt],
      );
      expect(writableOffDebts(null), isEmpty);
    });
  });
}
