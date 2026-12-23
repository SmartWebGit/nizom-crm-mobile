import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/data/salary_repository.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

final _payButton = find.widgetWithText(
  AppButton,
  'Выплатить ${formatTjs(3000)}',
);

void main() {
  group('rights', () {
    test('a payroll card is for the Manager and the SuperAdmin only', () {
      const path = '/finance/salary/records/5';
      expect(canAccessPath(Role.manager, path), isTrue);
      expect(canAccessPath(Role.superAdmin, path), isTrue);
      expect(canAccessPath(Role.admin, path), isFalse);
      expect(canAccessPath(Role.mentor, path), isFalse);
    });
  });

  group('repository', () {
    test('calculate-all says who the server could not count and why', () async {
      final adapter = FakeHttpAdapter.json({
        'data': [
          {'fullName': 'Алиев Фаррух', 'calculationError': null},
          {'fullName': 'Каримова Нигора', 'calculationError': 'Нет договора'},
          {'fullName': 'Рахимов Дилшод', 'calculationError': '  '},
        ],
      });
      final failed = await SalaryRepository(fakeDio(adapter))
          .calculateAll(month: 11, year: 2026, centerId: 3);
      expect(failed, [(name: 'Каримова Нигора', message: 'Нет договора')]);
      expect(adapter.requests.single.path, '/Payroll/calculate-all');
    });

    test('payslip PDFs are read as bytes, one or the whole month', () async {
      final adapter = FakeHttpAdapter(
        (options) async => ResponseBody.fromBytes([37, 80, 68, 70], 200),
      );
      final repository = SalaryRepository(fakeDio(adapter));
      final one = await repository.payslipPdf(42);
      await repository.payslipsPdf(month: 11, year: 2026, centerId: 3);
      expect(one, [37, 80, 68, 70]);
      expect(adapter.requests.first.path, '/Payroll/records/42/payslip/pdf');
      expect(adapter.requests.last.path, '/Payroll/payslips/pdf');
      expect(adapter.requests.last.queryParameters, {
        'month': 11,
        'year': 2026,
        'centerId': 3,
      });
    });

    test('a bulk payout carries no idempotency key', () async {
      final adapter = FakeHttpAdapter.json({
        'data': {'requested': 2, 'succeeded': 2, 'items': <Object>[]},
      });
      await SalaryRepository(fakeDio(adapter))
          .payBulk([1, 2], method: PaymentMethod.cash);
      expect(adapter.requests.single.headers['Idempotency-Key'], isNull);
    });
  });

  group('pay sheet', () {
    Future<FakeHttpAdapter> open(
      WidgetTester tester, {
      required List<int> ids,
      required Map<String, Object?> payResult,
      bool readOnly = false,
    }) async {
      final adapter = FakeHttpAdapter(
        (options) async => jsonBody({'statusCode': 200, 'data': payResult}),
      );
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                SalaryPaySheet.show(context, recordIds: ids, amount: 3000),
            child: const Text('open'),
          ),
        ),
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(readOnly),
          currentRoleProvider.overrideWithValue(Role.manager),
        ],
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('a retry after a refusal sends the same key', (tester) async {
      var calls = 0;
      final adapter = FakeHttpAdapter((options) async {
        return jsonBody({
          'message': 'Касса закрыта',
        }, statusCode: calls++ == 0 ? 400 : 200);
      });
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                SalaryPaySheet.show(context, recordIds: [42], amount: 3000),
            child: const Text('open'),
          ),
        ),
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(Role.manager),
        ],
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final played = recordSounds();
      final pay = _payButton;
      await tester.tap(pay);
      await tester.pumpAndSettle();
      await tester.tap(pay);
      await tester.pumpAndSettle();
      expect(played, [AppSound.error, AppSound.moneyOut]);

      final keys = adapter.requests
          .map((r) => r.headers['Idempotency-Key'])
          .toList();
      expect(keys, hasLength(2));
      expect(keys.first, isNotNull);
      expect(keys.first, keys.last);
    });

    testWidgets('a bulk payout nobody got keeps the form and says why', (
      tester,
    ) async {
      final adapter = await open(
        tester,
        ids: [1, 2],
        payResult: {
          'requested': 2,
          'succeeded': 0,
          'items': [
            {'success': false, 'fullName': 'A', 'message': 'К выплате -500'},
          ],
        },
      );
      await tester.tap(_payButton);
      await tester.pumpAndSettle();

      expect(adapter.requests.single.path, '/Payroll/pay-bulk');
      expect(find.text('A: К выплате -500'), findsOneWidget);
      expect(find.byType(SalaryPaySheet), findsOneWidget);
    });

    testWidgets('a paused subscription locks the pay button', (tester) async {
      final adapter = await open(
        tester,
        ids: [42],
        payResult: const {},
        readOnly: true,
      );
      await tester.tap(_payButton);
      await tester.pumpAndSettle();
      expect(adapter.requests, isEmpty);
    });
  });
}
