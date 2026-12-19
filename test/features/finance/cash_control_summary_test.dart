import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_control_summary_body.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// The summary of the cash control leads to the lists: a counter opens its tab, a cashier's
/// button opens their operations without a receipt.
void main() {
  CashTab? opened;
  int? cashier;

  Future<void> show(WidgetTester tester, CashControlSummary summary) {
    opened = null;
    cashier = null;
    return pumpApp(
      tester,
      SingleChildScrollView(
        child: CashControlSummaryBody(
          summary: summary,
          onOpenTab: (tab) => opened = tab,
          onOpenWithoutReceipt: (id) => cashier = id,
        ),
      ),
    );
  }

  testWidgets('a counter opens its tab; a zero counter is not shown', (
    tester,
  ) async {
    await show(
      tester,
      const CashControlSummary(
        totals: CashierTotals(),
        smsProblems: 3,
        attendingNotPaying: 2,
      ),
    );

    expect(find.text(_l10n.cashSuspiciousPhones), findsNothing);
    await tester.tap(find.text(_l10n.cashSmsProblems));
    expect(opened, CashTab.sms);
    await tester.tap(find.text(_l10n.cashAttendingNotPaying));
    expect(opened, CashTab.attending);
  });

  testWidgets('a cashier with top-ups without a receipt has the button', (
    tester,
  ) async {
    await show(
      tester,
      const CashControlSummary(
        totals: CashierTotals(),
        cashiers: [
          CashierTotals(userId: 5, name: 'Касса Один', withoutReceiptCount: 2),
          CashierTotals(userId: 6, name: 'Касса Два'),
        ],
      ),
    );

    final button = find.text('${_l10n.cashNoReceipt} · 2');
    expect(button, findsOneWidget);
    await tester.ensureVisible(button);
    await tester.tap(button);
    expect(cashier, 5);
  });
}
