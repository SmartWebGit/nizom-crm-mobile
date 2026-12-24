import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/features/groups/domain/first_period.dart';
import 'package:nizom_crm_mobile/features/groups/domain/transfer_preview.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/join_preview_block.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

/// What `join-preview` says when nothing is to be chosen: the period is paid or already charged.
void main() {
  Future<void> show(WidgetTester tester, String status) async {
    await pumpApp(
      tester,
      JoinPreviewBlock(
        target: (kind: TransferKind.cohort, targetId: 7, studentId: 501),
        picked: null,
        onChanged: (FirstPeriod _) {},
      ),
      overrides: [
        dioProvider.overrideWithValue(
          fakeDio(
            FakeHttpAdapter.json({
              'data': {
                'periodStart': '2026-12-01',
                'periodEnd': '2027-01-01',
                'amount': 300,
                'choiceRequired': false,
                'periodStatus': status,
              },
            }),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a paid period: nothing to pay', (tester) async {
    await show(tester, 'Paid');
    expect(
      find.text(_l10n.joinPeriodPaid('01.12.2026 – 31.12.2026')),
      findsOneWidget,
    );
    expect(find.text(_l10n.joinChoiceOptional), findsNothing);
  });

  testWidgets('a period already charged keeps its sum', (tester) async {
    await show(tester, 'Invoiced');
    expect(
      find.text(
        _l10n.joinPeriodInvoiced('01.12.2026 – 31.12.2026', '300\u00A0TJS'),
      ),
      findsOneWidget,
    );
  });
}
