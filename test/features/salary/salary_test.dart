import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_month_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

Map<String, Object?> _row({
  int? recordId,
  int? status,
  int level = 0,
  int action = 3,
  num net = 0,
  String name = 'Каримова Нигора',
  List<Map<String, Object?>> issues = const [],
}) => {
  'recordId': recordId,
  'mentorId': 1,
  'employeeUserId': null,
  'fullName': name,
  'status': status,
  'level': level,
  'nextAction': action,
  'grossAmount': net,
  'netAmount': net,
  'issues': issues,
};

Map<String, Object?> _close(List<Map<String, Object?>> rows) => {
  'isClosed': false,
  'totals': {
    'staffCount': rows.length,
    'notCalculatedCount': 1,
    'calculatedCount': 1,
    'approvedCount': 1,
    'paidCount': 0,
    'calculatedNetAmount': 3400,
    'approvedNetAmount': 3000,
    'paidNetAmount': 0,
    'totalNetAmount': 6400,
  },
  'rows': rows,
  'mentorsWithoutContract': [
    {'mentorId': 9, 'fullName': 'Саидов Бехруз', 'lessonCount': 2},
  ],
};

Map<String, Object?> _record({
  int status = 1,
  num net = 3400,
  bool stale = false,
}) => {
  'id': 41,
  'mentorId': 1,
  'fullName': 'Каримова Нигора',
  'month': 8,
  'year': 2026,
  'status': status,
  'isStale': stale,
  'fixedAmount': 3000,
  'bonusAmount': 400,
  'grossAmount': 3400,
  'netAmount': net,
  'lines': [
    {'kind': 0, 'rate': 3000, 'amount': 3000, 'quantity': 31, 'base': 31},
    {'kind': 77, 'amount': 1},
  ],
  'adjustments': [
    {
      'id': 5,
      'type': 0,
      'amount': 400,
      'reason': 'Лучший месяц',
      'canDelete': true,
    },
  ],
  'events': [
    {'kind': 0, 'userName': 'Менеджер Карим'},
  ],
};

void main() {
  group('domain', () {
    test('a closing row reads its status, level, action and known reasons', () {
      final row = PayrollCloseRow.fromJson(
        _row(
          recordId: 41,
          status: 1,
          level: 1,
          action: 1,
          net: 3400,
          issues: [
            {'code': 2, 'level': 1},
            {'code': 4, 'level': 1, 'count': 2},
            {'code': 99, 'level': 2},
          ],
        ),
      );
      expect(row.status, PayrollStatus.calculated);
      expect(row.level, PayrollCloseLevel.attention);
      expect(row.nextAction, PayrollCloseAction.approve);
      expect(row.issues.map((i) => i.code), [
        PayrollCloseIssue.stale,
        PayrollCloseIssue.unconfirmedLessons,
      ]);
      expect(row.issues.last.count, 2);
    });

    test('a row without a record has no status', () {
      final row = PayrollCloseRow.fromJson(_row(level: 2, action: 0));
      expect(row.recordId, isNull);
      expect(row.status, isNull);
      expect(row.nextAction, PayrollCloseAction.calculate);
    });

    test('a record drops a line of a kind it does not know', () {
      final record = PayrollRecord.fromJson(_record());
      expect(record.lines, hasLength(1));
      expect(record.adjustments.single.canDelete, isTrue);
      expect(record.isLocked, isFalse);
      expect(PayrollRecord.fromJson(_record(status: 2)).isLocked, isTrue);
    });

    test('the bulk answer lists the refusals with their reasons', () {
      final result = PayrollBulkResult.fromJson({
        'requested': 3,
        'succeeded': 1,
        'items': [
          {'success': true, 'fullName': 'A'},
          {'success': false, 'fullName': 'B', 'message': 'К выплате -500'},
          {'success': false, 'fullName': null, 'message': null},
        ],
      });
      expect(result.failed, 2);
      expect(result.failures.first.message, 'К выплате -500');
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget child, {
      Role role = Role.manager,
      Object? data,
      int? pickedCenter,
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        if (options.method == 'GET') {
          return jsonBody({'statusCode': 200, 'data': data});
        }
        return jsonBody({'statusCode': 200, 'data': null});
      });
      await tester.binding.setSurfaceSize(const Size(400, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        child,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
          effectiveCenterIdProvider.overrideWithValue(pickedCenter ?? 3),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('the month shows the totals, the people and the buttons', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SalaryMonthScreen(),
        data: _close([
          _row(level: 2, action: 0, name: 'Алиев Фаррух'),
          _row(recordId: 41, status: 1, level: 1, action: 1, net: 3400),
          _row(
            recordId: 42,
            status: 2,
            action: 2,
            net: 3000,
            name: 'Рахимов Дилшод',
          ),
        ]),
      );

      expect(adapter.requests.first.path, '/Payroll/month-close');
      expect(adapter.requests.first.queryParameters['centerId'], 3);
      expect(find.text('Алиев Фаррух'), findsOneWidget);
      expect(find.text('Не рассчитано'), findsWidgets);
      expect(find.text('Саидов Бехруз'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Рассчитать всех'), findsOneWidget);
      expect(find.textContaining('Утвердить 1'), findsOneWidget);
      expect(find.textContaining('Выплатить 1'), findsOneWidget);
    });

    testWidgets('a person with nothing counted is counted by one tap', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SalaryMonthScreen(),
        data: _close([_row(level: 2, action: 0, name: 'Алиев Фаррух')]),
      );

      await tester.tap(find.text('Алиев Фаррух'));
      await tester.pumpAndSettle();

      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Payroll/calculate');
      final body = post.data as Map<String, dynamic>;
      expect(body['mentorId'], 1);
      expect(body['centerId'], 3);
    });

    testWidgets('a pay press carries one idempotency key and the method', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                SalaryPaySheet.show(context, recordIds: [42], amount: 3000),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Переводом'));
      await tester.tap(find.widgetWithText(AppButton, 'Выплатить 3 000 TJS'));
      await tester.pumpAndSettle();

      final post = adapter.requests.single;
      expect(post.path, '/Payroll/42/pay');
      expect((post.data as Map)['paymentMethod'], 2);
      expect(post.headers['Idempotency-Key'], isNotEmpty);
    });

    testWidgets('a calculated record offers to approve; a negative one to '
        'carry the debt', (tester) async {
      await pump(
        tester,
        const SalaryRecordScreen(recordId: 41),
        data: _record(),
      );
      expect(find.widgetWithText(AppButton, 'Утвердить'), findsOneWidget);
      expect(find.text('Лучший месяц'), findsOneWidget);
      expect(find.text('31 из 31'), findsOneWidget);

      await pump(
        tester,
        const SalaryRecordScreen(recordId: 41),
        data: _record(net: -200),
      );
      expect(find.widgetWithText(AppButton, 'Перенести долг'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Утвердить'), findsNothing);
    });

    testWidgets('an approved record can be paid or taken back; no more '
        'corrections', (tester) async {
      await pump(
        tester,
        const SalaryRecordScreen(recordId: 41),
        data: _record(status: 2),
      );
      expect(find.widgetWithText(AppButton, 'Выплатить'), findsOneWidget);
      expect(
        find.widgetWithText(AppButton, 'Снять утверждение'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppButton, 'Добавить премию, штраф или аванс'),
        findsNothing,
      );
    });

    testWidgets('a super admin without a branch is asked to pick one', (
      tester,
    ) async {
      final adapter = FakeHttpAdapter.json({'statusCode': 200});
      await pumpApp(
        tester,
        const SalaryMonthScreen(),
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          currentRoleProvider.overrideWithValue(Role.superAdmin),
          effectiveCenterIdProvider.overrideWithValue(null),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Выберите филиал'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });
  });
}
