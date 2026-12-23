import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/screens/salary_record_screen.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_adjustment_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_correction_sheet.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_line_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_field.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/record_sounds.dart';
import 'support/salary_samples.dart';

final _l10n = AppLocalizationsRu();

/// The card of record 41 over a fake server that sends [record]; [refusal]: how it answers a
/// change.
Future<FakeHttpAdapter> _open(
  WidgetTester tester,
  Map<String, Object?> record, {
  bool readOnly = false,
  Refusal? refusal,
}) async {
  final server = salaryServer(
    get: {
      '/Payroll/records/41': record,
      '/Payroll/manual-line-titles': ['Замена урока', 'Проезд'],
    },
    write: (_, _) => refusal,
  );
  await pumpSalary(
    tester,
    const SalaryRecordScreen(recordId: 41),
    server,
    readOnly: readOnly,
  );
  return server;
}

/// The one request that changed something.
RequestOptions _change(FakeHttpAdapter server) =>
    server.requests.singleWhere((request) => request.method != 'GET');

int _reads(FakeHttpAdapter server) =>
    server.requests.where((r) => r.path == '/Payroll/records/41').length;

Finder _field(String label) => find.descendant(
  of: find.widgetWithText(AppTextField, label),
  matching: find.byType(TextField),
);

/// The button of the open sheet: the card under it has one with the same words.
Finder _submit(String label) => find.widgetWithText(AppButton, label).last;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('added by hand', () {
    Future<void> openForm(WidgetTester tester) => _tap(
      tester,
      find.widgetWithText(AppButton, _l10n.salaryAdjustmentSubmit),
    );

    testWidgets('a bonus goes into the record, and the card is read again', (
      tester,
    ) async {
      final server = await _open(tester, recordJson());
      await openForm(tester);
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '200,5');
      await tester.enterText(_field(_l10n.salaryReasonLabel), ' За план ');
      final before = _reads(server);
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      final request = _change(server);
      expect(request.path, '/Payroll/adjustments');
      expect(request.data, {
        'payrollRecordId': 41,
        'type': 0,
        'amount': 200.5,
        'reason': 'За план',
      });
      expect(find.byType(SalaryAdjustmentSheet), findsNothing);
      expect(find.text(_l10n.salaryAdjustmentAdded), findsOneWidget);
      expect(_reads(server), before + 1);
    });

    testWidgets('an advance says that it is paid from the cash desk now', (
      tester,
    ) async {
      final server = await _open(tester, recordJson());
      await openForm(tester);
      expect(find.text(_l10n.salaryAdvanceHint), findsNothing);
      await _tap(tester, find.text(_l10n.salaryAdjAdvance));
      expect(find.text(_l10n.salaryAdvanceHint), findsOneWidget);
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '300');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Просили');
      final sounds = recordSounds();
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      expect((_change(server).data as Map)['type'], 2);
      expect(sounds, contains(AppSound.moneyOut));
    });

    testWidgets('a line of one\'s own: a usual title, taken off the pay', (
      tester,
    ) async {
      final server = await _open(tester, recordJson());
      await openForm(tester);
      await _tap(tester, find.text(_l10n.salaryAdjManualLine));
      await _tap(tester, find.text('Проезд'));
      await _tap(tester, find.text(_l10n.salaryManualMinus));
      expect(find.text(_l10n.salaryManualMinusHint), findsOneWidget);
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '150');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Такси');
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      final request = _change(server);
      expect(request.path, '/Payroll/manual-lines');
      expect(request.data, {
        'payrollRecordId': 41,
        'title': 'Проезд',
        'amount': -150.0,
        'reason': 'Такси',
      });
    });

    testWidgets('an empty form sends nothing and says what is missing', (
      tester,
    ) async {
      final server = await _open(tester, recordJson());
      await openForm(tester);
      await _tap(tester, find.text(_l10n.salaryAdjManualLine));
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '0');
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      expect(find.text(_l10n.salaryManualTitleMissing), findsOneWidget);
      expect(find.text(_l10n.payrollRateInvalid), findsOneWidget);
      expect(find.text(_l10n.salaryReasonMissing), findsOneWidget);
      expect(server.requests.where((r) => r.method != 'GET'), isEmpty);
    });

    testWidgets('a closed month: it goes to the next one, and says so', (
      tester,
    ) async {
      final server = await _open(tester, recordJson(status: 3));
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.salaryAdjustmentAddNext),
      );
      expect(find.text(_l10n.salaryAdjustmentNextHint), findsOneWidget);
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '80');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Забыли');
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      expect(_change(server).data, {
        'mentorId': 1,
        'month': 9,
        'year': 2026,
        'centerId': 3,
        'correctsPayrollRecordId': 41,
        'type': 0,
        'amount': 80.0,
        'reason': 'Забыли',
      });
    });

    testWidgets(
      'approved meanwhile: the form says so, the card is read again',
      (tester) async {
        final server = await _open(
          tester,
          recordJson(),
          refusal: (
            status: 409,
            code: 'PAYROLL_LOCKED',
            message: 'Месяц уже утверждён',
          ),
        );
        await openForm(tester);
        await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '200');
        await tester.enterText(_field(_l10n.salaryReasonLabel), 'План');
        final before = _reads(server);
        await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

        expect(find.byType(SalaryAdjustmentSheet), findsOneWidget);
        expect(find.text('Месяц уже утверждён'), findsOneWidget);
        expect(_reads(server), before + 1);
      },
    );

    testWidgets('no answer to an advance: check first, it may be in already', (
      tester,
    ) async {
      final server = await _open(tester, recordJson(), refusal: lostAnswer);
      await openForm(tester);
      await _tap(tester, find.text(_l10n.salaryAdjAdvance));
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '300');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Просили');
      final before = _reads(server);
      await _tap(tester, _submit(_l10n.salaryAdjustmentSubmit));

      expect(find.byType(SalaryAdjustmentSheet), findsOneWidget);
      expect(find.text(_l10n.salaryAdjustmentUnsure), findsOneWidget);
      expect(_reads(server), before + 1);
    });

    testWidgets(
      'a bonus is changed: its kind stays, the sum and the reason go',
      (tester) async {
        final server = await _open(tester, recordJson());
        await _tap(tester, find.text('Лучший месяц'));
        await _tap(tester, find.text(_l10n.salaryAdjustmentEdit));
        expect(find.text(_l10n.salaryAdjFine), findsNothing);
        await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '500');
        await _tap(tester, _submit(_l10n.salarySave));

        final request = _change(server);
        expect(request.method, 'PUT');
        expect(request.path, '/Payroll/adjustments/5');
        expect(request.data, {'amount': 500.0, 'reason': 'Лучший месяц'});
      },
    );

    testWidgets("a line of one's own keeps its sign and title when changed", (
      tester,
    ) async {
      final server = await _open(
        tester,
        recordJson(
          adjustments: [
            {
              'id': 8,
              'type': 6,
              'title': 'Проезд',
              'amount': -150,
              'reason': 'Такси',
              'canEdit': true,
            },
          ],
        ),
      );
      await _tap(tester, find.text('Проезд'));
      expect(find.text(_l10n.salaryAdjustmentDelete), findsNothing);
      await _tap(tester, find.text(_l10n.salaryAdjustmentEdit));
      await tester.enterText(_field(_l10n.salaryAdjustmentAmount), '90');
      await _tap(tester, _submit(_l10n.salarySave));
      expect(_change(server).data, {
        'amount': -90.0,
        'reason': 'Такси',
        'title': 'Проезд',
      });
    });

    testWidgets('an advance is only deleted, and the money comes back', (
      tester,
    ) async {
      final server = await _open(
        tester,
        recordJson(
          adjustments: [
            {
              'id': 6,
              'type': 2,
              'amount': 300,
              'reason': 'Просили',
              'canDelete': true,
            },
          ],
        ),
      );
      await _tap(tester, find.text('Просили'));
      expect(find.text(_l10n.salaryAdjustmentEdit), findsNothing);
      await _tap(tester, find.text(_l10n.salaryAdjustmentDelete));
      expect(find.text(_l10n.salaryAdvanceDeleteMessage), findsOneWidget);
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Ошибка');
      await _tap(tester, _submit(_l10n.salaryAdjustmentDelete));

      final request = _change(server);
      expect(request.method, 'DELETE');
      expect(request.path, '/Payroll/adjustments/6');
      expect(request.data, {'reason': 'Ошибка'});
    });

    testWidgets('what the server does not let change opens nothing', (
      tester,
    ) async {
      await _open(
        tester,
        recordJson(
          adjustments: [
            {'id': 7, 'type': 7, 'amount': 0.4},
          ],
        ),
      );
      await _tap(tester, find.text(_l10n.salaryAdjRounding).last);
      expect(find.text(_l10n.salaryAdjustmentEdit), findsNothing);
      expect(find.text(_l10n.salaryAdjustmentDelete), findsNothing);
    });

    testWidgets('a paused subscription: the forms do not open', (tester) async {
      await _open(tester, recordJson(), readOnly: true);
      await openForm(tester);
      expect(find.byType(SalaryAdjustmentSheet), findsNothing);
      await _tap(tester, find.text('Лучший месяц'));
      expect(find.text(_l10n.salaryAdjustmentEdit), findsNothing);
    });
  });

  testWidgets('lines without keys, own and late ones, stand side by side; '
      'only what can be corrected has an arrow', (tester) async {
    await _open(
      tester,
      recordJson(
        lines: [
          lineJson(),
          lineJson(key: null, amount: 100),
          lineJson(
            kind: 5,
            key: null,
            amount: 50,
            extra: {'sourceMonth': 7, 'sourceYear': 2026},
          ),
        ],
      ),
    );
    expect(find.byType(SalaryLineTile), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byType(SalaryLineTile),
        matching: find.byIcon(LucideIcons.chevronRight),
      ),
      findsOneWidget,
    );
  });

  group('the sum of a counted line', () {
    final formula = find.text('31 из 31 дн. × ${formatTjs(3000)}');

    /// A line of 2 500 instead of the counted 3 000, plus [extra].
    Map<String, Object?> corrected([Map<String, Object?> extra = const {}]) =>
        recordJson(
          lines: [
            lineJson(
              amount: 2500,
              extra: {
                'isCorrected': true,
                'correctionId': 12,
                'correctionReason': 'Болел',
                ...extra,
              },
            ),
          ],
        );

    testWidgets('is corrected with a reason; zero is "do not pay it"', (
      tester,
    ) async {
      final server = await _open(tester, recordJson());
      await _tap(tester, formula);
      expect(find.text(_l10n.salaryLineCountedLabel), findsOneWidget);
      expect(find.text(_l10n.salaryLineRevert), findsNothing);
      await _tap(tester, _submit(_l10n.salarySave));
      expect(find.text(_l10n.salaryLineAmountInvalid), findsOneWidget);

      await tester.enterText(_field(_l10n.salaryLineNewAmount), '0');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Не работал');
      await _tap(tester, _submit(_l10n.salarySave));
      final request = _change(server);
      expect(request.path, '/Payroll/line-corrections');
      expect(request.data, {
        'payrollRecordId': 41,
        'lineKey': 'fixed:7',
        'amount': 0.0,
        'reason': 'Не работал',
      });
      expect(find.text(_l10n.salaryLineSaved), findsOneWidget);
    });

    testWidgets('a corrected line shows both sums and why; it is changed, not '
        'corrected twice', (tester) async {
      final server = await _open(tester, corrected());
      expect(find.text(formatTjs(2500)), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(_l10n.salaryLineCounted(formatTjs(3000)))),
        findsOneWidget,
      );
      expect(
        find.textContaining(_l10n.salaryLineReason('Болел')),
        findsOneWidget,
      );

      await _tap(tester, find.textContaining(_l10n.salaryLineReason('Болел')));
      await tester.enterText(_field(_l10n.salaryLineNewAmount), '2600');
      await _tap(tester, _submit(_l10n.salarySave));
      final request = _change(server);
      expect(request.method, 'PUT');
      expect(request.path, '/Payroll/adjustments/12');
      expect(request.data, {'amount': 2600.0, 'reason': 'Болел'});
    });

    testWidgets('goes back to the counted sum, with a reason', (tester) async {
      final server = await _open(tester, corrected());
      await _tap(tester, find.textContaining(_l10n.salaryLineReason('Болел')));
      await _tap(tester, _submit(_l10n.salaryLineRevert));
      expect(find.byType(SalaryLineCorrectionSheet), findsNothing);
      expect(find.text(_l10n.salaryLineRevertMessage), findsOneWidget);
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Принёс справку');
      await _tap(tester, _submit(_l10n.salaryLineRevert));
      final request = _change(server);
      expect(request.method, 'DELETE');
      expect(request.path, '/Payroll/adjustments/12');
      expect(request.data, {'reason': 'Принёс справку'});
    });

    testWidgets('the calculation moved on: keep the sum, or take the new one', (
      tester,
    ) async {
      final record = corrected({
        'calculationChanged': true,
        'calculatedAmountAtCorrection': 2900,
      });
      var server = await _open(tester, record);
      expect(
        find.text(
          _l10n.salaryLineChanged(
            formatTjs(2900),
            formatTjs(3000),
            formatTjs(2500),
          ),
        ),
        findsOneWidget,
      );
      await _tap(tester, find.text(_l10n.salaryLineKeep));
      expect(_change(server).method, 'PUT');
      expect(_change(server).data, {'amount': 2500, 'reason': 'Болел'});

      server = await _open(tester, record);
      await _tap(tester, find.text(_l10n.salaryLineTakeNew));
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'Новый расчёт');
      await _tap(tester, _submit(_l10n.salaryLineRevert));
      expect(_change(server).method, 'DELETE');
    });

    testWidgets('a line the calculation has no more is kept or deleted', (
      tester,
    ) async {
      await _open(tester, corrected({'missingFromCalculation': true}));
      expect(
        find.text(_l10n.salaryLineMissing(formatTjs(2500))),
        findsOneWidget,
      );
      await _tap(
        tester,
        find.widgetWithText(AppButton, _l10n.salaryAdjustmentDelete),
      );
      expect(find.text(_l10n.salaryAdjustmentDeleteMessage), findsOneWidget);
    });

    testWidgets('the line is gone under the open form: the form closes', (
      tester,
    ) async {
      final server = await _open(
        tester,
        recordJson(),
        refusal: (status: 404, code: 'PAYROLL_LINE_NOT_FOUND', message: null),
      );
      await _tap(tester, formula);
      await tester.enterText(_field(_l10n.salaryLineNewAmount), '10');
      await tester.enterText(_field(_l10n.salaryReasonLabel), 'x');
      final before = _reads(server);
      await _tap(tester, _submit(_l10n.salarySave));
      expect(find.byType(SalaryLineCorrectionSheet), findsNothing);
      expect(find.text(_l10n.errorPayrollLineNotFound), findsOneWidget);
      expect(_reads(server), before + 1);
    });

    testWidgets('is not touched in a closed month or without its key', (
      tester,
    ) async {
      await _open(tester, recordJson(status: 2));
      await _tap(tester, formula);
      expect(find.byType(SalaryLineCorrectionSheet), findsNothing);

      await _open(tester, recordJson(lines: [lineJson(key: null)]));
      await _tap(tester, formula);
      expect(find.byType(SalaryLineCorrectionSheet), findsNothing);
    });
  });
}
