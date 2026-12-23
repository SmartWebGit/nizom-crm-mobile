import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/domain/payroll_contract_form.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_sheet.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contracts_section.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';

const _version = {
  'id': 41,
  'effectiveFrom': '2026-11-01',
  'effectiveTo': null,
  'isCurrent': true,
  'isLocked': false,
  'components': [
    {'kind': 0, 'rate': 2000, 'fixedByWorkedDays': true},
    {'kind': 5, 'rate': 10, 'fixedByWorkedDays': false},
    {'kind': 99, 'rate': 1},
  ],
  'description': 'после испытательного срока',
};

void main() {
  group('domain', () {
    test('a version reads its period and drops a kind it does not know', () {
      final contract = PayrollContract.fromJson(_version);
      expect(contract.isCurrent, isTrue);
      expect(contract.effectiveTo, isNull);
      expect(contract.components.map((c) => c.kind), [
        PayrollComponentKind.fixed,
        PayrollComponentKind.percentage,
      ]);
      expect(contract.components.first.fixedByWorkedDays, isTrue);
    });

    test('a new version cuts the one it starts inside of, the day before', () {
      final open = PayrollContract.fromJson(_version);
      expect(
        open.endsWhenReplacedOn(DateTime(2026, 12)),
        DateTime(2026, 11, 30),
      );
      // The same day or an earlier one: the server refuses, there is no end to show.
      expect(open.endsWhenReplacedOn(DateTime(2026, 11)), isNull);
      expect(open.endsWhenReplacedOn(DateTime(2026, 10, 5)), isNull);

      final closed = open.copyWith(effectiveTo: DateTime(2026, 11, 20));
      expect(
        closed.endsWhenReplacedOn(DateTime(2026, 11, 20)),
        DateTime(2026, 11, 19),
      );
      expect(closed.endsWhenReplacedOn(DateTime(2026, 11, 21)), isNull);
    });

    test('a version ends the day before the next one starts', () {
      PayrollContract from(DateTime day) => PayrollContract.fromJson({
        ..._version,
        'effectiveFrom': formatApiDate(day),
      });
      final versions = [
        from(DateTime(2027)),
        from(DateTime(2026, 11)),
        from(DateTime(2026, 6)),
      ];
      expect(
        versions.lastFreeDay(DateTime(2026, 8, 4)),
        DateTime(2026, 10, 31),
      );
      // The version of the same day is not after it: the server refuses such a period itself.
      expect(versions.lastFreeDay(DateTime(2026, 11)), DateTime(2026, 12, 31));
      expect(versions.lastFreeDay(DateTime(2027, 2)), isNull);
      expect(const <PayrollContract>[].lastFreeDay(DateTime(2027)), isNull);
    });

    test('an employee may hold a salary, a day rate and an hour rate only', () {
      expect(const PayrollSubject.employee(5).kinds, [
        PayrollComponentKind.fixed,
        PayrollComponentKind.daily,
        PayrollComponentKind.hourly,
      ]);
      expect(const PayrollSubject.mentor(5).kinds, PayrollComponentKind.values);
    });

    test('the body names the person on a new version and not on an edit', () {
      final form = PayrollContractForm(
        effectiveFrom: DateTime(2026, 11),
        components: const [
          PayrollComponent(kind: PayrollComponentKind.perLesson, rate: 50),
          PayrollComponent(
            kind: PayrollComponentKind.fixed,
            rate: 2000,
            fixedByWorkedDays: true,
          ),
        ],
        description: '  заметка ',
      );
      final created = form.toJson(subject: const PayrollSubject.mentor(12));
      expect(created['mentorId'], 12);
      expect(created.containsKey('employeeUserId'), isFalse);
      expect(created['effectiveFrom'], '2026-11-01');
      expect(created['effectiveTo'], isNull);
      expect(created['description'], 'заметка');
      expect(created['components'], [
        {'kind': 3, 'rate': 50.0},
        {'kind': 0, 'rate': 2000.0, 'fixedByWorkedDays': true},
      ]);
      expect(form.toJson().containsKey('mentorId'), isFalse);
    });

    test('rates: above 0, a share up to 100, a comma is fine', () {
      const fixed = PayrollComponentKind.fixed;
      const percent = PayrollComponentKind.percentage;
      expect(PayrollContractRules.validRate(fixed, '2000,5'), isTrue);
      expect(PayrollContractRules.validRate(fixed, '0'), isFalse);
      expect(PayrollContractRules.validRate(fixed, ''), isFalse);
      expect(PayrollContractRules.validRate(fixed, '10000001'), isFalse);
      expect(PayrollContractRules.validRate(percent, '100'), isTrue);
      expect(PayrollContractRules.validRate(percent, '101'), isFalse);
    });

    test('the end may not come before the start', () {
      final from = DateTime(2026, 11, 10);
      expect(PayrollContractRules.validPeriod(from, null), isTrue);
      expect(PayrollContractRules.validPeriod(from, from), isTrue);
      expect(
        PayrollContractRules.validPeriod(from, DateTime(2026, 11, 9)),
        isFalse,
      );
    });
  });

  group('screens', () {
    Future<FakeHttpAdapter> pump(
      WidgetTester tester,
      Widget child, {
      Role role = Role.manager,
      Object history = const [],
    }) async {
      final adapter = FakeHttpAdapter((options) async {
        if (options.method == 'GET') {
          return jsonBody({'statusCode': 200, 'data': history});
        }
        return jsonBody({'statusCode': 200});
      });
      await tester.binding.setSurfaceSize(const Size(400, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        child,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(role),
        ],
      );
      await tester.pumpAndSettle();
      return adapter;
    }

    testWidgets('a new teacher contract goes out with the picked kinds', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SingleChildScrollView(
          child: PayrollContractsSection(subject: PayrollSubject.mentor(12)),
        ),
      );
      expect(
        adapter.requests.single.path,
        '/PayrollContract/mentor/12/history',
      );
      expect(find.textContaining('Договора пока нет'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Добавить договор'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Оклад'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '2000');
      await tester.tap(find.text('По дням'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Добавить договор').last);
      await tester.pumpAndSettle();

      final post = adapter.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/PayrollContract');
      final body = post.data as Map<String, dynamic>;
      expect(body['mentorId'], 12);
      expect(body['effectiveTo'], isNull);
      expect(body['components'], [
        {'kind': 0, 'rate': 2000.0, 'fixedByWorkedDays': true},
      ]);
    });

    testWidgets(
      'the term is one range: a second day in the calendar sets the end',
      (tester) async {
        final adapter = await pump(
          tester,
          const SingleChildScrollView(
            child: PayrollContractsSection(subject: PayrollSubject.mentor(12)),
          ),
          history: [_version],
        );

        await tester.tap(find.textContaining('Оклад 2'));
        await tester.pumpAndSettle();
        // The version has no end: the field reads "from 01.11.2026".
        await tester.tap(find.byType(AppDateRangeField));
        await tester.pumpAndSettle();
        await tester.tap(find.text('20'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(AppButton, 'Готово'));
        await tester.pumpAndSettle();
        expect(find.text('01.11.2026 — 20.11.2026'), findsOneWidget);

        await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
        await tester.pumpAndSettle();

        final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
        final body = put.data as Map<String, dynamic>;
        expect(body['effectiveFrom'], '2026-11-01');
        expect(body['effectiveTo'], '2026-11-20');
      },
    );

    testWidgets('new terms start with the pay in force and say when it ends', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SingleChildScrollView(
          child: PayrollContractsSection(subject: PayrollSubject.mentor(12)),
        ),
        history: [_version],
      );
      // An edit of the version in force would change the months behind.
      expect(find.widgetWithText(AppButton, 'Добавить договор'), findsNothing);
      await tester.tap(
        find.widgetWithText(AppButton, 'Изменить условия с даты'),
      );
      await tester.pumpAndSettle();

      final today = parseDay(dushanbeToday())!;
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      expect(
        find.text('Текущий договор закончится ${formatDate(yesterday)}'),
        findsOneWidget,
      );
      expect(
        find.text('Оклад × отработанные дни / план по табелю'),
        findsOneWidget,
      );
      expect(find.text('Новые условия'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '2500');
      await tester.tap(find.widgetWithText(AppButton, 'Сохранить'));
      await tester.pumpAndSettle();

      final body =
          adapter.requests.firstWhere((r) => r.method == 'POST').data as Map;
      expect(body['effectiveFrom'], formatApiDate(today));
      expect(body['components'], [
        {'kind': 0, 'rate': 2500.0, 'fixedByWorkedDays': true},
        {'kind': 5, 'rate': 10.0},
      ]);
      // The note is about the old terms.
      expect(body.containsKey('description'), isFalse);
    });

    testWidgets(
      'a version shows its note, and the clock opens who changed it',
      (tester) async {
        final adapter = await pump(
          tester,
          const SingleChildScrollView(
            child: PayrollContractsSection(subject: PayrollSubject.mentor(12)),
          ),
          history: [_version],
        );
        expect(
          find.textContaining('после испытательного срока'),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('История изменений'));
        await tester.pumpAndSettle();
        expect(adapter.requests.last.path, '/Audit/PayrollContract/41');
        expect(find.text('История записи'), findsOneWidget);
      },
    );

    testWidgets('a form with nothing picked says so and sends nothing', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => PayrollContractSheet.show(
              context,
              subject: const PayrollSubject.employee(7),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      // An employee has three kinds only.
      expect(find.text('За урок'), findsNothing);
      expect(find.text('За час'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Добавить договор'));
      await tester.pumpAndSettle();

      expect(find.text('Выберите хотя бы одно'), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('a closed version explains why it cannot change', (
      tester,
    ) async {
      final adapter = await pump(
        tester,
        const SingleChildScrollView(
          child: PayrollContractsSection(subject: PayrollSubject.mentor(12)),
        ),
        history: [
          {..._version, 'isLocked': true},
        ],
      );
      expect(find.text('Месяц закрыт'), findsOneWidget);

      await tester.tap(find.textContaining('Оклад 2'));
      await tester.pump();

      expect(find.textContaining('уже утверждена'), findsOneWidget);
      expect(adapter.requests.where((r) => r.method != 'GET'), isEmpty);
    });

    test('only a manager and a super admin set pay', () {
      expect(can(Role.manager, AppAction.employeesContract), isTrue);
      expect(can(Role.superAdmin, AppAction.employeesContract), isTrue);
      expect(can(Role.admin, AppAction.employeesContract), isFalse);
    });
  });
}
