import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_record.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_group_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_history_tab.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_pay_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_reason_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_record_actions.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/read_only_banner.dart';

import '../../support/fake_http_adapter.dart';
import 'support/salary_samples.dart';

final _l10n = AppLocalizationsRu();

/// The card of record 41 over a fake server that sends [record].
Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  Map<String, Object?> record, {
  bool readOnly = false,
  FutureOr<Object?> Function(String method, String path)? write,
}) async {
  final server = salaryServer(
    get: {'/Payroll/records/41': record},
    write: write,
  );
  await pumpSalary(
    tester,
    const SalaryRecordScreen(recordId: 41),
    server,
    readOnly: readOnly,
  );
  return server;
}

Finder _button(String label) => find.widgetWithText(AppButton, label);

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip(_l10n.salaryMoreActions));
  await tester.pumpAndSettle();
}

void main() {
  group('the next step', () {
    testWidgets('a counted month is approved; below zero the debt is carried', (
      tester,
    ) async {
      await _open(tester, recordJson());
      expect(_button(_l10n.salaryApprove), findsOneWidget);

      final server = await _open(tester, recordJson(net: -200));
      expect(_button(_l10n.salaryApprove), findsNothing);
      expect(
        find.text(_l10n.salaryNegativeTitle(formatTjs(200))),
        findsOneWidget,
      );
      await tester.tap(_button(_l10n.salaryCarryDebt));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Договорились');
      await tester.tap(
        find.descendant(
          of: find.byType(SalaryReasonSheet),
          matching: _button(_l10n.salaryCarryDebt),
        ),
      );
      await tester.pumpAndSettle();
      final post = server.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Payroll/41/carry-debt');
      expect(post.data, {'reason': 'Договорились'});
    });

    testWidgets('changed data: count again first, approve as it is in "⋯"', (
      tester,
    ) async {
      final server = await _open(tester, recordJson(stale: true));
      expect(find.text(_l10n.salaryStaleTitle), findsOneWidget);
      expect(_button(_l10n.salaryApprove), findsNothing);

      await tester.tap(_button(_l10n.salaryRecalculate));
      await tester.pumpAndSettle();
      final count = server.requests.firstWhere((r) => r.method == 'POST');
      expect(count.path, '/Payroll/calculate');
      expect(count.data, {
        'mentorId': 1,
        'month': 8,
        'year': 2026,
        'centerId': 3,
      });

      await _openMenu(tester);
      expect(find.text(_l10n.salaryRecalculate), findsOneWidget);
      await tester.tap(find.text(_l10n.salaryApproveStale));
      await tester.pumpAndSettle();
      expect(
        server.requests.lastWhere((r) => r.method == 'POST').path,
        '/Payroll/41/approve',
      );
    });

    testWidgets('an approved month is paid; "⋯" takes the approval back', (
      tester,
    ) async {
      final server = await _open(
        tester,
        recordJson(status: 2, extra: {'approvedDate': '2026-09-01T06:00:00Z'}),
      );
      expect(_button(_l10n.salaryPay), findsOneWidget);
      expect(find.text('Утверждено 01.09.2026 · ждёт выплаты'), findsOneWidget);
      // The month takes no more corrections: they go to the next one.
      expect(_button(_l10n.salaryAdjustmentSubmit), findsNothing);
      expect(_button(_l10n.salaryAdjustmentAddNext), findsOneWidget);

      await _openMenu(tester);
      expect(find.text(_l10n.salaryRecalculate), findsNothing);
      await tester.tap(find.text(_l10n.salaryUnapprove));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).last, 'Ошибка');
      await tester.tap(_button(_l10n.salaryUnapprove));
      await tester.pumpAndSettle();
      final post = server.requests.firstWhere((r) => r.method == 'POST');
      expect(post.path, '/Payroll/41/unapprove');
      expect(post.data, {'reason': 'Ошибка'});
    });

    testWidgets('a paid month has no step; its receipt can be sent', (
      tester,
    ) async {
      await _open(
        tester,
        recordJson(
          status: 3,
          extra: {
            'paidDate': '2026-09-05T06:00:00Z',
            'paymentMethod': 0,
            'receiptCode': 'abc',
          },
        ),
      );
      expect(find.byType(SalaryRecordActions), findsNothing);
      expect(find.textContaining('Выплачено 05.09.2026'), findsOneWidget);
      expect(_button(_l10n.walletShareReceipt), findsOneWidget);
      await _openMenu(tester);
      expect(find.text(_l10n.salaryUnapprove), findsNothing);
      expect(find.text(_l10n.auditTitle), findsOneWidget);
    });

    test('a role without the right has no step', () {
      final record = PayrollRecord.fromJson(recordJson());
      expect(SalaryRecordActions.hasStep(record, Role.manager), isTrue);
      expect(SalaryRecordActions.hasStep(record, Role.admin), isFalse);
      expect(SalaryRecordActions.hasStep(record, null), isFalse);
    });

    testWidgets('a paused subscription: only the history is left in "⋯"', (
      tester,
    ) async {
      final server = await _open(tester, recordJson(), readOnly: true);
      await tester.tap(_button(_l10n.salaryApprove));
      await tester.pumpAndSettle();
      expect(server.requests.where((r) => r.method != 'GET'), isEmpty);

      await _openMenu(tester);
      expect(find.text(_l10n.auditTitle), findsOneWidget);
      expect(find.text(_l10n.salaryRecalculate), findsNothing);
    });
  });

  group('one step at a time', () {
    testWidgets('a sum that is counted again from "⋯" is not approved yet', (
      tester,
    ) async {
      final counted = Completer<Object?>();
      final server = await _open(
        tester,
        recordJson(),
        write: (_, path) =>
            path == '/Payroll/calculate' ? counted.future : null,
      );
      await _openMenu(tester);
      await tester.tap(find.text(_l10n.salaryRecalculate));
      await tester.pump(const Duration(seconds: 1));

      AppButton approve() => tester.widget(find.byType(AppButton).last);
      expect(approve().loading, isTrue);
      await tester.tap(find.byTooltip(_l10n.salaryMoreActions));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(_l10n.salaryRecalculate), findsNothing);

      counted.complete(null);
      await tester.pumpAndSettle();
      expect(approve().loading, isFalse);
      expect(server.requests.where((r) => r.method == 'POST'), hasLength(1));
    });

    testWidgets('a payment without an answer: the card is read again, the '
        'repeat has the same key, a changed form a new one', (tester) async {
      final server = await _open(
        tester,
        recordJson(status: 2),
        write: (_, _) => lostAnswer,
      );
      int reads() =>
          server.requests.where((r) => r.path == '/Payroll/records/41').length;
      List<Object?> keys() => [
        for (final request in server.requests)
          if (request.method == 'POST') request.headers['Idempotency-Key'],
      ];
      await tester.tap(_button(_l10n.salaryPay));
      await tester.pumpAndSettle();
      final submit = _button(_l10n.salaryPaySubmit(formatTjs(3400)));
      final before = reads();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.byType(SalaryPaySheet), findsOneWidget);
      expect(reads(), before + 1);

      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(keys().toSet(), hasLength(1));

      await tester.enterText(find.byType(EditableText).last, 'Аванс выдан');
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(keys(), hasLength(3));
      expect(keys().toSet(), hasLength(2));
    });
  });

  group('what stands in the way', () {
    testWidgets('a paused subscription is told at the top', (tester) async {
      await _open(tester, recordJson(), readOnly: true);
      expect(find.byType(ReadOnlyBanner), findsOneWidget);
    });

    testWidgets('a draft says why there is no sum', (tester) async {
      await _open(tester, recordJson(status: 0, net: 0));
      expect(find.text(_l10n.salaryDraftHint), findsOneWidget);
      expect(_button(_l10n.salaryCalculate), findsOneWidget);
      // There is nothing to print yet.
      expect(find.text(_l10n.salaryPayslip), findsNothing);
    });

    testWidgets('unmarked lessons: their days, and the list of them', (
      tester,
    ) async {
      final groups = {
        'groups': [
          {
            'groupId': 3,
            'groupName': 'IELTS-2',
            'unconfirmedLessonCount': 2,
            'unconfirmedLessonDates': ['2026-08-04', '2026-08-06'],
          },
          {'groupId': 4, 'groupName': 'IELTS-3'},
        ],
      };
      await _open(tester, recordJson(status: 2, extra: groups));
      expect(find.textContaining('IELTS-2: 4, 6 авг'), findsOneWidget);
      expect(find.text(_l10n.salaryUnconfirmedOpen), findsNothing);

      await _open(tester, recordJson(extra: groups));
      expect(find.textContaining(_l10n.salaryUnconfirmedHint), findsOneWidget);
      await tester.tap(find.text(_l10n.salaryUnconfirmedOpen));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'opened /unmarked-lessons?mentorId=1&from=2026-08-01&to=2026-08-31',
        ),
        findsOneWidget,
      );
    });

    testWidgets("only today's lessons are not marked: the list has none", (
      tester,
    ) async {
      await _open(
        tester,
        recordJson(
          extra: {
            'groups': [
              {
                'groupId': 3,
                'groupName': 'IELTS-2',
                'unconfirmedLessonCount': 1,
                'unconfirmedLessonDates': [dushanbeToday()],
              },
            ],
          },
        ),
      );
      expect(find.textContaining('IELTS-2: '), findsOneWidget);
      expect(find.text(_l10n.salaryUnconfirmedOpen), findsNothing);
    });

    testWidgets('corrections the calculation has moved away from', (
      tester,
    ) async {
      await _open(tester, recordJson(extra: {'correctionWarnings': 1}));
      expect(find.text(_l10n.salaryIssueCorrections(1)), findsOneWidget);
      expect(find.text(_l10n.salaryCorrectionsHint), findsOneWidget);
    });
  });

  group('the parts of the card', () {
    testWidgets('how the sum adds up', (tester) async {
      await _open(
        tester,
        recordJson(
          net: 3150,
          extra: {
            'plannedWorkDays': 26,
            'workedDays': 22,
            'fineAmount': 50,
            'advanceDeduction': 200,
          },
        ),
      );
      expect(
        find.text('Отработано 22 из 26 дн. · на оклад не влияет'),
        findsOneWidget,
      );
      expect(find.text(_l10n.salaryAmountGross), findsOneWidget);
      expect(find.text(formatTjs(-50)), findsOneWidget);
      expect(find.text(formatTjs(-200)), findsOneWidget);
      expect(find.text('31 из 31 дн. × ${formatTjs(3000)}'), findsOneWidget);
      expect(find.text('Лучший месяц'), findsOneWidget);
    });

    testWidgets("a teacher's groups, and their students in a sheet", (
      tester,
    ) async {
      await _open(
        tester,
        recordJson(
          extra: {
            'groups': [
              {
                'groupId': 3,
                'groupName': 'IELTS-2',
                'courseName': 'Английский',
                'actualCollected': 500,
                'expectedAmount': 1000,
                'collectionPercentage': 50,
                'lessonsTaughtByMentor': 7,
                'totalLessonsInGroup': 8,
                'lessonDates': ['2026-08-04', '2026-08-06'],
                'students': [
                  {
                    'studentId': 52,
                    'studentName': 'Фаридун Эшонов',
                    'expectedAmount': 500,
                    'actualPaid': 500,
                    'paymentStatus': 1,
                  },
                  {
                    'studentId': 53,
                    'studentName': 'Лола Назарова',
                    'expectedAmount': 500,
                    'actualPaid': 0,
                    'balance': 500,
                    'paymentStatus': 2,
                    'isActive': false,
                  },
                ],
              },
            ],
            'substitutions': [
              {
                'date': '2026-08-11',
                'groupName': 'IELTS-2',
                'direction': 0,
                'otherMentorName': 'Алиев Фаррух',
                'isHeld': false,
              },
            ],
          },
        ),
      );
      await tester.tap(find.text('${_l10n.salaryTabGroups} · 1'));
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
      expect(find.text(_l10n.salaryGroupPaid(1, 2)), findsOneWidget);
      expect(
        find.text(_l10n.salarySubstitutionBy('Алиев Фаррух')),
        findsOneWidget,
      );
      expect(find.text(_l10n.journalNotHeld), findsOneWidget);

      await tester.tap(find.text('IELTS-2').first);
      await tester.pumpAndSettle();
      expect(find.text('7 из 8'), findsOneWidget);
      expect(find.text('4, 6 авг'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      expect(find.text('−${formatTjs(500)}'), findsOneWidget);
      expect(find.textContaining(_l10n.membershipLeft), findsOneWidget);

      await tester.tap(find.text('Лола Назарова'));
      await tester.pumpAndSettle();
      expect(find.byType(SalaryGroupSheet), findsNothing);
      expect(find.text('opened /students/53'), findsOneWidget);
    });

    testWidgets('an employee has no groups; the history is its own tab', (
      tester,
    ) async {
      await _open(tester, recordJson(employee: true));
      expect(find.text(_l10n.salaryTabGroups), findsNothing);
      expect(find.text('Менеджер Карим'), findsNothing);
      await tester.tap(find.text(_l10n.salaryHistoryTitle));
      await tester.pumpAndSettle();
      expect(find.text('Менеджер Карим'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SalaryHistoryTab),
          matching: find.text(_l10n.salaryEventCalculated),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a tap on the person opens their card', (tester) async {
      await _open(tester, recordJson(employee: true));
      await tester.tap(find.text('Каримова Нигора'));
      await tester.pumpAndSettle();
      expect(find.text('opened /employees/5'), findsOneWidget);
    });
  });
}
