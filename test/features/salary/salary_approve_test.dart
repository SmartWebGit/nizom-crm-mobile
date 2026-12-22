import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_repository.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_approve_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_actions.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_actions.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

PayrollRecord _record(num net, num rounded) => PayrollRecord.fromJson({
  'id': 5,
  'status': 1,
  'netAmount': net,
  'roundedNetAmount': rounded,
});

Future<FakeHttpAdapter> _pump(WidgetTester tester, Widget child) async {
  final adapter = FakeHttpAdapter.json({
    'data': {'requested': 2, 'succeeded': 2, 'items': <Object>[]},
  });
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    child,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(Role.manager),
    ],
  );
  await tester.pumpAndSettle();
  return adapter;
}

/// The sheet's own button: the screen under it has one with the same words.
final _confirm = find.descendant(
  of: find.byType(SalaryApproveSheet),
  matching: find.widgetWithText(AppButton, _l10n.salaryApprove),
);

void main() {
  test('approve is rounded unless the exact sum is asked for', () async {
    final adapter = FakeHttpAdapter.json({'data': null});
    final repository = SalaryRepository(fakeDio(adapter));
    await repository.approve(5);
    await repository.approve(6, useExactAmounts: true);
    expect(adapter.requests.first.queryParameters, {'useExactAmounts': false});
    expect(adapter.requests.last.queryParameters, {'useExactAmounts': true});
  });

  testWidgets('a payout with dirams asks; the rounded sum is preselected', (
    tester,
  ) async {
    final adapter = await _pump(
      tester,
      SalaryRecordActions(record: _record(69.5, 70)),
    );
    await tester.tap(find.widgetWithText(AppButton, _l10n.salaryApprove));
    await tester.pumpAndSettle();
    expect(find.text(formatTjs(70)), findsOneWidget);
    expect(adapter.requests, isEmpty);

    await tester.tap(find.text(_l10n.salaryApproveExact));
    await tester.pumpAndSettle();
    expect(find.text(formatTjs(69.5)), findsOneWidget);
    await tester.tap(_confirm);
    await tester.pumpAndSettle();

    expect(adapter.requests.single.path, '/Payroll/5/approve');
    expect(adapter.requests.single.queryParameters, {'useExactAmounts': true});
  });

  testWidgets('a whole payout is approved in one press', (tester) async {
    final adapter = await _pump(
      tester,
      SalaryRecordActions(record: _record(70, 70)),
    );
    await tester.tap(find.widgetWithText(AppButton, _l10n.salaryApprove));
    await tester.pumpAndSettle();

    expect(find.byType(SalaryApproveSheet), findsNothing);
    expect(adapter.requests.single.queryParameters, {'useExactAmounts': false});
  });

  testWidgets('a bulk approval sends the choice with the ids', (tester) async {
    final month = PayrollMonthClose.fromJson({
      'totals': <String, Object>{},
      'rows': [
        {'recordId': 1, 'status': 1, 'netAmount': 10.4, 'roundedNetAmount': 10},
        {'recordId': 2, 'status': 1, 'netAmount': 20.4, 'roundedNetAmount': 20},
      ],
    });
    final adapter = await _pump(tester, SalaryMonthActions(month: month));
    await tester.tap(find.text(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();
    // The sum of the rounded rows (30), not the rounded sum (31).
    expect(find.text(formatTjs(30)), findsOneWidget);
    await tester.tap(_confirm);
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.path, '/Payroll/approve-bulk');
    expect(request.data, {
      'recordIds': [1, 2],
      'useExactAmounts': false,
    });
  });
}
