import 'dart:async';

import 'package:dio/dio.dart' show RequestOptions, ResponseBody;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/finance_reports_providers.dart';
import 'package:nizom_crm_mobile/features/payroll_contracts/presentation/widgets/payroll_contract_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_month_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_bulk_failures_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'support/salary_samples.dart';

final _l10n = AppLocalizationsRu();

/// The month on screen is the current one of Dushanbe.
final _today = parseDay(dushanbeToday())!;

Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  List<Map<String, Object?>> rows, {
  Map<String, Object?>? sums,
  bool isClosed = false,
  bool readOnly = false,
  Object? answer,
  List<Map<String, Object?>> contracts = const [],
}) async {
  final server = salaryServer(
    get: {
      '/Payroll/month-close': monthCloseJson(rows, isClosed: isClosed),
      '/Payroll/records/paginated': {'statistics': sums},
      '/PayrollContract/mentor/9/history': contracts,
    },
    write: (_, _) => answer,
  );
  await pumpSalary(
    tester,
    const SalaryMonthScreen(),
    server,
    readOnly: readOnly,
  );
  return server;
}

/// A button of the question over the screen.
Finder _confirm(String label) => find.descendant(
  of: find.byType(AppConfirmDialog),
  matching: find.text(label),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The menu of the person: what a long press opens.
Future<void> _openMenu(
  WidgetTester tester, [
  String name = 'Каримова Нигора',
]) => tester.longPress(find.text(name)).then((_) => tester.pumpAndSettle());

void _expectMenu(List<String> labels) {
  final all = {
    _l10n.salaryCalculate,
    _l10n.salaryApprove,
    _l10n.salaryApproveStale,
    _l10n.salaryPay,
    _l10n.salaryRecalculate,
    _l10n.salaryAdvanceAction,
    _l10n.salaryBonusAction,
    _l10n.unmarkedTitle,
    _l10n.auditHistoryAction,
    _l10n.salaryRowMentorCard,
    _l10n.salaryRowEmployeeCard,
  };
  expect({
    for (final label in all)
      if (find.text(label).evaluate().isNotEmpty) label,
  }, labels.toSet());
}

void main() {
  testWidgets('the totals, the people and the buttons of the month', (
    tester,
  ) async {
    final server = await _open(tester, [
      closeRowJson(level: 2, action: 0, name: 'Алиев Фаррух'),
      closeRowJson(
        mentorId: 2,
        recordId: 41,
        status: 1,
        level: 1,
        action: 1,
        net: 3400,
      ),
      closeRowJson(
        mentorId: 3,
        recordId: 42,
        status: 2,
        action: 2,
        net: 3000,
        name: 'Рахимов Дилшод',
      ),
    ]);

    expect(server.requests.first.path, '/Payroll/month-close');
    expect(server.requests.first.queryParameters['centerId'], 3);
    expect(find.text('Алиев Фаррух'), findsOneWidget);
    expect(find.text('Не рассчитано'), findsWidgets);
    expect(find.text('Саидов Бехруз'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Рассчитать всех'), findsOneWidget);
    expect(find.textContaining('Утвердить 1'), findsOneWidget);
    expect(find.textContaining('Выплатить 1'), findsOneWidget);
  });

  testWidgets('what the money is made of; a month without it has no block', (
    tester,
  ) async {
    await _open(
      tester,
      [closeRowJson(recordId: 41, status: 1, net: 3400)],
      sums: {
        'totalGrossAmount': 9000,
        'totalBonusAmount': 400,
        'totalFineAmount': 0,
        'totalAdvanceDeduction': 700,
        'totalNetAmount': 8300,
      },
    );
    expect(find.text(_l10n.salarySumBonuses), findsOneWidget);
    expect(find.text(formatTjs(-700)), findsOneWidget);
    expect(find.text(formatTjs(8300)), findsOneWidget);
    // Nothing was fined: the line stays out.
    expect(find.text(_l10n.salarySumFines), findsNothing);

    await _open(tester, [closeRowJson()], sums: {'totalGrossAmount': 0});
    expect(find.text(_l10n.salaryAmountGross), findsNothing);
  });

  testWidgets('another month does not stand over the sums of this one', (
    tester,
  ) async {
    ResponseBody sums(num net) => jsonBody({
      'data': {
        'statistics': {'totalGrossAmount': net, 'totalNetAmount': net},
      },
    });
    final earlier = Completer<ResponseBody>();
    final server = FakeHttpAdapter((options) async {
      if (options.path == '/Payroll/month-close') {
        return jsonBody({'data': monthCloseJson([])});
      }
      return options.queryParameters['month'] == _today.month
          ? sums(8300)
          : await earlier.future;
    });
    await pumpSalary(tester, const SalaryMonthScreen(), server);
    expect(find.text(formatTjs(8300)), findsWidgets);

    ProviderScope.containerOf(tester.element(find.byType(SalaryMonthScreen)))
        .read(reportMonthProvider.notifier)
        .shift(-1);
    // The grey blocks of the new sums shimmer for as long as there is no answer.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(formatTjs(8300)), findsNothing);

    earlier.complete(sums(7100));
    await tester.pumpAndSettle();
    expect(find.text(formatTjs(7100)), findsWidgets);
  });

  testWidgets('the check says how many people are in each level', (
    tester,
  ) async {
    await _open(tester, [
      closeRowJson(level: 2),
      closeRowJson(mentorId: 2, level: 2, name: 'Алиев Фаррух'),
      closeRowJson(mentorId: 3, level: 1, name: 'Рахимов Дилшод'),
    ]);
    await _tap(tester, find.text(_l10n.salaryLevelFilter));
    expect(find.textContaining(' · 2'), findsOneWidget);
    expect(find.textContaining(' · 1'), findsOneWidget);
    expect(find.textContaining(' · 0'), findsOneWidget);
  });

  testWidgets('a paused subscription is told at the top', (tester) async {
    await _open(tester, [closeRowJson()]);
    expect(find.byType(ReadOnlyBanner), findsNothing);
    await _open(tester, [closeRowJson()], readOnly: true);
    expect(find.byType(ReadOnlyBanner), findsOneWidget);
  });

  testWidgets('everyone is paid: the month says it is closed', (tester) async {
    await _open(tester, [
      closeRowJson(recordId: 41, status: 3, net: 3400),
    ], isClosed: true);
    expect(find.text(_l10n.salaryMonthClosed), findsOneWidget);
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

  group('a person of the month', () {
    testWidgets('not counted yet: a tap opens the menu, not an empty card', (
      tester,
    ) async {
      final server = await _open(tester, [closeRowJson(level: 2, action: 0)]);
      await _tap(tester, find.text('Каримова Нигора'));
      _expectMenu([
        _l10n.salaryCalculate,
        _l10n.salaryAdvanceAction,
        _l10n.salaryRowMentorCard,
      ]);
      await _tap(tester, find.text(_l10n.salaryCalculate));

      final post = server.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Payroll/calculate');
      expect(post.data, {
        'mentorId': 1,
        'month': _today.month,
        'year': _today.year,
        'centerId': 3,
      });
      expect(find.text(_l10n.salaryCalculated), findsOneWidget);
    });

    testWidgets('an advance before the calculation: a draft of the month', (
      tester,
    ) async {
      final server = await _open(tester, [closeRowJson(employeeId: 5)]);
      await _tap(tester, find.text('Каримова Нигора'));
      await _tap(tester, find.text(_l10n.salaryAdvanceAction));
      expect(find.text(_l10n.salaryAdjustmentDraftHint), findsOneWidget);
      expect(find.text(_l10n.salaryAdvanceHint), findsOneWidget);
      // The kind is chosen in the menu, the form does not ask again.
      expect(find.text(_l10n.salaryAdjustmentType), findsNothing);
      await tester.enterText(
        find.widgetWithText(AppTextField, _l10n.salaryAdjustmentAmount),
        '300',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, _l10n.salaryReasonLabel),
        'Просили',
      );
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.salaryAdjustmentSubmit),
      );
      expect(server.requests.firstWhere((r) => r.method == 'POST').data, {
        'employeeUserId': 5,
        'month': _today.month,
        'year': _today.year,
        'centerId': 3,
        'type': 2,
        'amount': 300.0,
        'reason': 'Просили',
      });
    });

    testWidgets('counted: a tap opens the card, a long press the steps', (
      tester,
    ) async {
      await _open(tester, [closeRowJson(recordId: 41, status: 1, net: 3400)]);
      await _openMenu(tester);
      _expectMenu([
        _l10n.salaryApprove,
        _l10n.salaryRecalculate,
        _l10n.salaryAdvanceAction,
        _l10n.salaryBonusAction,
        _l10n.auditHistoryAction,
        _l10n.salaryRowMentorCard,
      ]);
      await _tap(tester, find.text(_l10n.salaryRowMentorCard));
      expect(find.text('opened /mentors/1'), findsOneWidget);
    });

    testWidgets('changed data, a sum below zero, unmarked lessons', (
      tester,
    ) async {
      await _open(tester, [
        closeRowJson(
          recordId: 41,
          status: 1,
          net: 3400,
          issues: [
            {'code': 2, 'level': 1},
            {'code': 4, 'level': 1, 'count': 2},
          ],
        ),
        closeRowJson(
          recordId: 42,
          status: 1,
          net: -200,
          name: 'Рахимов Дилшод',
          employeeId: 6,
        ),
      ]);
      // A sum below zero cannot be approved here.
      await _openMenu(tester, 'Рахимов Дилшод');
      _expectMenu([
        _l10n.salaryRecalculate,
        _l10n.salaryAdvanceAction,
        _l10n.salaryBonusAction,
        _l10n.auditHistoryAction,
        _l10n.salaryRowEmployeeCard,
      ]);
      await _tap(tester, find.text(_l10n.salaryRowEmployeeCard));
      expect(find.text('opened /employees/6'), findsOneWidget);
      await _open(tester, [
        closeRowJson(
          recordId: 41,
          status: 1,
          net: 3400,
          issues: [
            {'code': 2, 'level': 1},
            {'code': 4, 'level': 1, 'count': 2},
          ],
        ),
      ]);
      await _openMenu(tester);
      _expectMenu([
        _l10n.salaryRecalculate,
        _l10n.salaryApproveStale,
        _l10n.salaryAdvanceAction,
        _l10n.salaryBonusAction,
        // The list of unmarked lessons stops at yesterday: on the 1st this month has none.
        if (_today.day > 1) _l10n.unmarkedTitle,
        _l10n.auditHistoryAction,
        _l10n.salaryRowMentorCard,
      ]);
    });

    testWidgets('unmarked lessons of a past month open their list', (
      tester,
    ) async {
      await _open(tester, [
        closeRowJson(
          recordId: 41,
          status: 1,
          net: 3400,
          issues: [
            {'code': 4, 'level': 1, 'count': 2},
          ],
        ),
      ]);
      ProviderScope.containerOf(tester.element(find.byType(SalaryMonthScreen)))
          .read(reportMonthProvider.notifier)
          .shift(-1);
      await tester.pumpAndSettle();
      await _openMenu(tester);
      await _tap(tester, find.text(_l10n.unmarkedTitle));
      expect(
        find.textContaining('opened /unmarked-lessons?mentorId=1&from='),
        findsOneWidget,
      );
    });

    testWidgets('while one step is on its way the row takes no other', (
      tester,
    ) async {
      final counted = Completer<Object?>();
      final server = salaryServer(
        get: {
          '/Payroll/month-close': monthCloseJson([
            closeRowJson(recordId: 41, status: 1, net: 3400),
          ]),
        },
        write: (_, _) => counted.future,
      );
      await pumpSalary(tester, const SalaryMonthScreen(), server);
      await _openMenu(tester);
      await tester.tap(find.text(_l10n.salaryRecalculate));
      await tester.pump(const Duration(seconds: 1));

      await tester.longPress(find.text('Каримова Нигора'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_l10n.salaryApprove), findsNothing);

      counted.complete(null);
      await tester.pumpAndSettle();
      await _openMenu(tester);
      expect(find.text(_l10n.salaryApprove), findsOneWidget);
    });

    testWidgets('approved: paid from the list, nothing is added any more', (
      tester,
    ) async {
      final server = await _open(tester, [
        closeRowJson(recordId: 42, status: 2, net: 3000),
      ]);
      await _openMenu(tester);
      _expectMenu([
        _l10n.salaryPay,
        _l10n.auditHistoryAction,
        _l10n.salaryRowMentorCard,
      ]);
      await _tap(tester, find.text(_l10n.salaryPay));
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.salaryPaySubmit(formatTjs(3000))),
      );
      final post = server.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Payroll/42/pay');
      expect(post.headers['Idempotency-Key'], isNotEmpty);
    });

    testWidgets('a paused subscription leaves what only reads', (tester) async {
      await _open(tester, [
        closeRowJson(recordId: 41, status: 1, net: 3400),
      ], readOnly: true);
      await _openMenu(tester);
      _expectMenu([_l10n.auditHistoryAction, _l10n.salaryRowMentorCard]);
    });
  });

  testWidgets('counting everyone asks first', (tester) async {
    final server = await _open(tester, [closeRowJson()]);
    bool isChange(RequestOptions request) => request.method != 'GET';

    await _tap(tester, find.text(_l10n.salaryCalculateAll));
    expect(find.text(_l10n.salaryCalculateAllMessage), findsOneWidget);
    await _tap(tester, _confirm(_l10n.cancel));
    expect(server.requests.where(isChange), isEmpty);

    await _tap(tester, find.text(_l10n.salaryCalculateAll));
    await _tap(tester, _confirm(_l10n.salaryCalculate));
    expect(
      server.requests.singleWhere(isChange).path,
      '/Payroll/calculate-all',
    );
    expect(find.text(_l10n.salaryCalculated), findsOneWidget);
  });

  testWidgets('who could not be counted is listed with the reason', (
    tester,
  ) async {
    await _open(
      tester,
      [closeRowJson(level: 2, action: 0)],
      answer: [
        {'fullName': 'Каримова Нигора', 'calculationError': 'Нет графика'},
        {'fullName': 'Рахимов Дилшод', 'calculationError': null},
      ],
    );
    await _tap(tester, find.text(_l10n.salaryCalculateAll));
    await _tap(tester, _confirm(_l10n.salaryCalculate));
    expect(find.byType(SalaryBulkFailuresSheet), findsOneWidget);
    expect(find.text(_l10n.salaryCalcFailuresTitle(1)), findsOneWidget);
    expect(find.text('Нет графика'), findsOneWidget);
    expect(find.text('Рахимов Дилшод'), findsNothing);
  });

  group('lessons without a contract', () {
    testWidgets('how many, when and in which groups; a tap opens the teacher', (
      tester,
    ) async {
      await _open(tester, [closeRowJson()]);
      expect(
        find.text('2 урока, проведено 1\n4 авг — 18 авг · IELTS-2 (2)'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Саидов Бехруз'));
      expect(find.text('opened /mentors/9'), findsOneWidget);
    });

    testWidgets('the contract starts on the first of them; the month is read '
        'again', (tester) async {
      final server = await _open(tester, [closeRowJson()]);
      await _tap(tester, find.text(_l10n.salaryWithoutContractAdd));
      final sheet = tester.widget<PayrollContractSheet>(
        find.byType(PayrollContractSheet),
      );
      expect(sheet.from, DateTime(2026, 8, 4));
      expect(find.textContaining('04.08.2026'), findsOneWidget);
      // The list behind is about many people: the form says whose contract it is.
      expect(
        find.descendant(
          of: find.byType(PayrollContractSheet),
          matching: find.text('Саидов Бехруз'),
        ),
        findsOneWidget,
      );

      int reads() =>
          server.requests.where((r) => r.path == '/Payroll/month-close').length;
      final before = reads();
      await _tap(tester, find.text(_l10n.payrollKindFixed));
      await tester.enterText(
        find.widgetWithText(
          AppTextField,
          _l10n.payrollRate(_l10n.payrollKindFixed),
        ),
        '2000',
      );
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.payrollCreateSubmit),
      );
      final body =
          server.requests.firstWhere((r) => r.method == 'POST').data as Map;
      expect(body['mentorId'], 9);
      expect(body['effectiveFrom'], '2026-08-04');
      expect(body['effectiveTo'], isNull);
      expect(reads(), before + 1);
    });

    testWidgets('a contract from later in the month: the new one ends the day '
        'before it, with the same pay', (tester) async {
      await _open(
        tester,
        [closeRowJson()],
        contracts: [
          {
            'id': 7,
            'effectiveFrom': '2026-08-15',
            'effectiveTo': null,
            'isCurrent': true,
            'components': [
              {'kind': 0, 'rate': 2000},
            ],
          },
        ],
      );
      await _tap(tester, find.text(_l10n.salaryWithoutContractAdd));
      expect(find.text('04.08.2026 — 14.08.2026'), findsOneWidget);
      expect(find.text('2000'), findsOneWidget);
    });
  });
}
