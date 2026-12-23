import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/providers/user_profile_provider.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/wallet_history_provider.dart';
import 'package:nizom_crm_mobile/features/student/presentation/screens/student_wallet_screen.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_due_section.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/student_wallet_hero.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_due_row.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_month.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_log_sheet.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_receipt_share_button.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// What the student owes: November's debt of Math, then December of English (overdue) and Math
/// (paid), as `payment-summary` sends them (students.md §8).
StudentPaymentSummary _summary() => StudentPaymentSummary.fromJson({
  'totalDue': 700,
  'previousDebt': 300,
  'totals': {'isOverdue': true},
  'previousDebtItems': [
    {
      'groupName': 'Математика',
      'amount': 300,
      'paidAmount': 0,
      'balance': 300,
      'year': 2026,
      'month': 11,
      'dueDate': '2026-11-05',
      'isOverdue': true,
    },
  ],
  'items': [
    {
      'groupName': 'Английский B1',
      'amount': 400,
      'paidAmount': 0,
      'balance': 400,
      'dueDate': '2026-12-05',
      'isOverdue': true,
    },
    {
      'groupName': 'Математика',
      'amount': 300,
      'paidAmount': 300,
      'balance': 0,
      'dueDate': '2026-12-05',
    },
  ],
});

WalletLog _log(int id, {String? receipt}) => WalletLog(
  id: id,
  amount: 500,
  operation: WalletOperation.topUp,
  isReversed: false,
  receiptCode: receipt,
);

void main() {
  testWidgets('the wallet: past debt first, overdue rows, all operations', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpApp(
      tester,
      const StudentWalletScreen(),
      scaffold: false,
      overrides: [
        selfStudentIdProvider.overrideWithValue(52),
        studentWalletBlockProvider(52).overrideWith(
          (ref) async => (
            wallet: const StudentWalletAccount(accountCode: '1', balance: 50),
            payment: _summary(),
          ),
        ),
        walletRecentLogsProvider(52).overrideWith(
          (ref) async => [for (var id = 1; id <= 5; id++) _log(id)],
        ),
      ],
    );

    final rows = tester
        .widgetList<WalletDueRow>(find.byType(WalletDueRow))
        .toList();
    expect(rows.map((row) => row.item.groupName), [
      'Математика',
      'Английский B1',
      'Математика',
    ]);
    expect(rows.first.pastMonth, isTrue);

    final tiles = tester
        .widgetList<AppTile>(
          find.descendant(
            of: find.byType(StudentDueSection),
            matching: find.byType(AppTile),
          ),
        )
        .toList();
    expect(tiles.map((tile) => tile.state), [
      TileState.attention,
      TileState.attention,
      TileState.normal,
    ]);
    // The past debt names its month; the paid month says so.
    expect(tiles.first.subtitle, contains(formatMonthYear(_l10n, 11, 2026)));
    expect(tiles.last.subtitle, _l10n.studentPaid);
    // The card above says the balance is short, once; it does not repeat the sum due.
    expect(find.text(_l10n.walletNotCoveredHint), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(StudentWalletHero),
        matching: find.text(formatTjs(700)),
      ),
      findsNothing,
    );
    expect(find.text(_l10n.walletAllOperations), findsOneWidget);
  });

  testWidgets('the card: the balance, and one line on whether to bring money', (
    tester,
  ) async {
    final dueAhead = StudentPaymentSummary.fromJson({
      'totalDue': 400,
      'items': [
        {
          'groupName': 'Английский B1',
          'amount': 400,
          'balance': 400,
          'dueDate': '2099-12-05',
        },
      ],
    });
    await pumpApp(
      tester,
      StudentWalletHero(
        wallet: const StudentWalletAccount(accountCode: '1', balance: 400),
        payment: dueAhead,
      ),
    );
    expect(find.text(formatTjs(400)), findsOneWidget);
    expect(find.text(_l10n.walletCoveredHint), findsOneWidget);

    await pumpApp(
      tester,
      StudentWalletHero(
        wallet: null,
        payment: StudentPaymentSummary.fromJson({'totalDue': 0}),
      ),
    );
    expect(find.text(_l10n.studentAllPaid), findsOneWidget);
    expect(find.text(_l10n.notSpecifiedMasculine), findsOneWidget);
  });

  testWidgets('nothing to pay says so', (tester) async {
    await pumpApp(
      tester,
      StudentDueSection(
        payment: StudentPaymentSummary.fromJson({'totalDue': 0}),
      ),
    );

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text(_l10n.studentPaymentEmpty), findsOneWidget);
  });

  testWidgets('an older server: the past debt is one row of its sum', (
    tester,
  ) async {
    await pumpApp(
      tester,
      StudentDueSection(
        payment: StudentPaymentSummary.fromJson({
          'totalDue': 300,
          'previousDebt': 300,
        }),
      ),
    );

    expect(find.text(_l10n.studentPreviousDebt), findsOneWidget);
    expect(find.text(formatTjs(300)), findsOneWidget);
    expect(find.text(_l10n.studentPaymentEmpty), findsNothing);
  });

  group('operation sheet', () {
    testWidgets('a charge: its month and the cashier, no receipt', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const WalletLogDetails(
          log: WalletLog(
            id: 905,
            amount: -300,
            operation: WalletOperation.monthlyCharge,
            isReversed: false,
            note: '12.2026 - Оплата за группу Английский B1',
            performedByUserId: 7,
            performedByName: 'Каримова Мадина',
          ),
        ),
      );

      // The month in the app's language, never the server's own note.
      expect(
        find.text(_l10n.walletForMonth(formatMonthYear(_l10n, 12, 2026))),
        findsOneWidget,
      );
      expect(find.textContaining('Оплата за группу'), findsNothing);
      expect(find.text(_l10n.walletCashier('Каримова Мадина')), findsOneWidget);
      expect(find.text(_l10n.studentOnlineReceipt), findsNothing);
      expect(find.byType(WalletReceiptShareButton), findsNothing);
    });

    testWidgets('a receipt that is not found says so inside the sheet', (
      tester,
    ) async {
      await pumpApp(
        tester,
        WalletLogDetails(log: _log(904, receipt: 'AB12')),
        overrides: [
          walletReceiptImageProvider('AB12')
              .overrideWith((ref) async => throw _notFound),
        ],
      );

      expect(find.text(_l10n.studentOnlineReceipt), findsOneWidget);
      expect(find.text(_l10n.walletReceiptMissing), findsOneWidget);
      expect(find.text(_l10n.retry), findsOneWidget);
      expect(find.byType(WalletReceiptShareButton), findsOneWidget);
    });
  });

  test('the month of a charge, and the cashier only for a person', () {
    const topUp = WalletLog(
      id: 1,
      amount: 500,
      operation: WalletOperation.topUp,
      isReversed: false,
      note: 'cash: 500',
      performedByName: 'Система',
    );
    expect(topUp.chargedMonth, isNull);
    expect(topUp.cashierName, isNull);
    const discount = WalletLog(
      id: 2,
      amount: 50,
      operation: WalletOperation.discount,
      isReversed: false,
      note: 'Скидка, 12.2026',
      performedByUserId: 7,
      performedByName: 'Каримова Мадина',
    );
    expect(discount.chargedMonth, (month: 12, year: 2026));
    // The server's own fields win over the text of the note.
    expect(discount.copyWith(forYear: 2027, forMonth: 1).chargedMonth, (
      month: 1,
      year: 2027,
    ));
    expect(discount.cashierName, 'Каримова Мадина');
  });

  test('a charge names its month and course group from the fields', () {
    final charge = WalletLog.fromJson({
      'id': 5,
      'typeKey': 'MonthlyCharge',
      'amount': -300,
      'note': 'a phrase in another format',
      'forYear': 2026,
      'forMonth': 11,
      'groupId': 41,
      'groupName': 'English A1',
    });
    expect(
      walletLogMonthLine(_l10n, charge),
      '${_l10n.walletForMonth(formatMonthYear(_l10n, 11, 2026))} · English A1',
    );
  });

  test('the month line: month and cluster, cluster alone, nothing', () {
    const charge = WalletLog(
      id: 3,
      amount: -400,
      operation: WalletOperation.monthlyCharge,
      isReversed: false,
      note: '11.2026 - Оплата за группу Flutter',
      clusterGroupName: 'IT-кластер',
    );
    expect(
      walletLogMonthLine(_l10n, charge),
      '${_l10n.walletForMonth(formatMonthYear(_l10n, 11, 2026))} · IT-кластер',
    );
    expect(
      walletLogMonthLine(_l10n, charge.copyWith(note: 'без месяца')),
      'IT-кластер',
    );
    expect(
      walletLogMonthLine(
        _l10n,
        charge.copyWith(note: null, clusterGroupName: null),
      ),
      isNull,
    );
    // A top-up's note ("cash: …") never becomes a month.
    expect(
      walletLogMonthLine(
        _l10n,
        const WalletLog(
          id: 4,
          amount: 500,
          operation: WalletOperation.topUp,
          isReversed: false,
          note: 'cash: 11.2026',
        ),
      ),
      isNull,
    );
  });
}

const _notFound = ApiException(kind: ApiErrorKind.notFound, statusCode: 404);
