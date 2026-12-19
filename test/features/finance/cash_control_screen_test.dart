import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_control_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// The cash control: the cashier's button of the summary opens the operations of that cashier
/// without a receipt, and the tabs carry the counters of the summary.
void main() {
  testWidgets('"No receipt" of a cashier opens their operations without one', (
    tester,
  ) async {
    final adapter = FakeHttpAdapter((request) async {
      if (request.path.endsWith('/summary')) {
        return jsonBody({
          'data': {
            'totals': <String, dynamic>{},
            'smsProblems': 4,
            'cashiers': [
              {'userId': 5, 'name': 'Касса Один', 'withoutReceiptCount': 2},
            ],
          },
        });
      }
      return jsonBody({
        'pageNumber': 1,
        'pageSize': 20,
        'totalPages': 1,
        'totalRecords': 0,
        'data': <Object>[],
      });
    });
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpApp(
      tester,
      const CashControlScreen(),
      scaffold: false,
      overrides: [dioProvider.overrideWithValue(fakeDio(adapter))],
    );
    await tester.pumpAndSettle();

    expect(find.text('4'), findsWidgets, reason: 'the counter on the tab');
    final button = find.text('${_l10n.cashNoReceipt} · 2');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    final asked = adapter.requests.lastWhere(
      (r) => r.path.endsWith('/operations'),
    );
    expect(asked.queryParameters['cashierId'], 5);
    expect(asked.queryParameters['withoutReceipt'], isTrue);
  });
}
