import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_repository.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_approve_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_bulk_failures_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_month_actions.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_people_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_actions.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _l10n = AppLocalizationsRu();

PayrollRecord _record(num net, num rounded) => PayrollRecord.fromJson({
  'id': 5,
  'status': 1,
  'netAmount': net,
  'roundedNetAmount': rounded,
});

Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Widget child, {
  Map<String, Object> result = const {
    'requested': 2,
    'succeeded': 2,
    'items': <Object>[],
  },
}) async {
  final adapter = FakeHttpAdapter.json({'data': result});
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

Finder _inPicker(String label) => find.descendant(
  of: find.byType(SalaryPeopleSheet),
  matching: find.widgetWithText(AppButton, label),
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

  PayrollMonthClose month() => PayrollMonthClose.fromJson({
    'totals': <String, Object>{},
    'rows': [
      {
        'recordId': 1,
        'fullName': 'Алиев',
        'status': 1,
        'netAmount': 10.4,
        'roundedNetAmount': 10,
      },
      {
        'recordId': 2,
        'fullName': 'Валиев',
        'status': 1,
        'netAmount': 20.4,
        'roundedNetAmount': 20,
      },
    ],
  });

  testWidgets('a bulk approval sends the choice with the ids', (tester) async {
    final adapter = await _pump(tester, SalaryMonthActions(month: month()));
    await tester.tap(find.text(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();
    // The sum of the rounded rows (30), not the rounded sum (31).
    expect(find.text(formatTjs(30)), findsOneWidget);
    await tester.tap(_inPicker(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();

    final request = adapter.requests.single;
    expect(request.path, '/Payroll/approve-bulk');
    expect(request.data, {
      'recordIds': [1, 2],
      'useExactAmounts': false,
    });
  });

  testWidgets('an unticked person is left out; nobody ticked: no step', (
    tester,
  ) async {
    final adapter = await _pump(tester, SalaryMonthActions(month: month()));
    await tester.tap(find.text(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n.salaryPickClear));
    await tester.pumpAndSettle();
    await tester.tap(_inPicker(_l10n.salaryApproveMany(0)));
    await tester.pumpAndSettle();
    expect(adapter.requests, isEmpty);

    await tester.tap(find.text('Валиев'));
    await tester.pumpAndSettle();
    await tester.tap(_inPicker(_l10n.salaryApproveMany(1)));
    await tester.pumpAndSettle();
    expect(adapter.requests.single.data, {
      'recordIds': [2],
      'useExactAmounts': false,
    });
  });

  testWidgets('no more people at a time than the server takes', (tester) async {
    await _pump(
      tester,
      SingleChildScrollView(
        child: SalaryPeopleSheet(
          rows: [
            for (var id = 1; id <= 202; id++)
              PayrollCloseRow.fromJson({
                'recordId': id,
                'fullName': 'P$id.',
                'status': 1,
                'netAmount': 1,
              }),
          ],
          approving: true,
        ),
      ),
    );
    expect(_inPicker(_l10n.salaryApproveMany(200)), findsOneWidget);

    await tester.ensureVisible(find.text('P201.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P201.'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.salaryPickLimit(200)), findsOneWidget);
    expect(_inPicker(_l10n.salaryApproveMany(200)), findsOneWidget);

    // One is left out: there is room for another.
    await tester.tap(find.text('P200.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('P201.'));
    await tester.pumpAndSettle();
    expect(_inPicker(_l10n.salaryApproveMany(200)), findsOneWidget);
  });

  testWidgets('who did not go through is listed with the reason', (
    tester,
  ) async {
    final played = recordSounds();
    await _pump(
      tester,
      SalaryMonthActions(month: month()),
      result: {
        'requested': 2,
        'succeeded': 1,
        'items': [
          {'success': false, 'fullName': 'Валиев', 'message': 'Нет договора'},
        ],
      },
    );
    await tester.tap(find.text(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();
    await tester.tap(_inPicker(_l10n.salaryApproveMany(2)));
    await tester.pumpAndSettle();

    expect(find.byType(SalaryBulkFailuresSheet), findsOneWidget);
    expect(find.text('Нет договора'), findsOneWidget);
    // It opens instead of a toast, so it is told like one.
    expect(played.where((sound) => sound.important), [AppSound.warning]);
  });

  group('paying the picked', () {
    PayrollMonthClose approved(int people) => PayrollMonthClose.fromJson({
      'totals': <String, Object>{},
      'rows': [
        for (var id = 1; id <= people; id++)
          {'recordId': id, 'fullName': 'P$id', 'status': 2, 'netAmount': id},
      ],
    });

    Future<void> openPaySheet(WidgetTester tester, String untick) async {
      await tester.tap(find.byType(AppButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(untick));
      await tester.pumpAndSettle();
      await tester.tap(_inPicker(_l10n.salaryPickNext));
      await tester.pumpAndSettle();
    }

    testWidgets('one left of two is paid alone, with a key', (tester) async {
      final adapter = await _pump(
        tester,
        SalaryMonthActions(month: approved(2)),
      );
      await openPaySheet(tester, 'P1');
      await tester.tap(find.text(_l10n.salaryPaySubmit(formatTjs(2))));
      await tester.pumpAndSettle();

      final request = adapter.requests.single;
      expect(request.path, '/Payroll/2/pay');
      expect(request.headers['Idempotency-Key'], isNotNull);
    });

    testWidgets('a partial payout: the picked ids, then who was refused', (
      tester,
    ) async {
      final adapter = await _pump(
        tester,
        SalaryMonthActions(month: approved(3)),
        result: {
          'requested': 2,
          'succeeded': 1,
          'succeededNetAmount': 1,
          'items': [
            {'success': false, 'fullName': 'P3', 'message': 'Касса пуста'},
          ],
        },
      );
      await openPaySheet(tester, 'P2');
      await tester.tap(find.text(_l10n.salaryPaySubmit(formatTjs(4))));
      await tester.pumpAndSettle();

      expect((adapter.requests.single.data as Map)['recordIds'], [1, 3]);
      expect(find.byType(SalaryPaySheet), findsNothing);
      expect(find.byType(SalaryBulkFailuresSheet), findsOneWidget);
      expect(find.text('Касса пуста'), findsOneWidget);
    });
  });
}
