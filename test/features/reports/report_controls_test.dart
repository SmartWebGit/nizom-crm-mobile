import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

import 'support/pump_reports.dart';

final _l10n = AppLocalizationsRu();

Finder _row(String title) => find.widgetWithText(AppTile, title);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _apply(WidgetTester tester) =>
    _tap(tester, find.widgetWithText(AppButton, _l10n.reportsApply));

void main() {
  const payments = ReportScreen(link: ReportLink('payments'));

  testWidgets('order: a column, then the way in words that fit it', (
    tester,
  ) async {
    final (:server, opened: _) = await pumpReports(tester, payments);
    await tapControl(tester, _l10n.groupsSortTitle);

    // The server cannot sort by a comment.
    expect(_row('Комментарий'), findsNothing);
    expect(find.text(_l10n.reportsSortDateDown), findsNothing);
    expect(
      find.text('Дата оплаты · ${_l10n.reportsSortDateDown}'),
      findsOneWidget,
    );

    await _tap(tester, _row('Дата оплаты').last);
    expect(find.text(_l10n.reportsSortDateDown), findsOneWidget);
    await _tap(tester, _row('Студент'));
    expect(find.text(_l10n.reportsSortDateDown), findsNothing);
    expect(find.text(_l10n.reportsSortTextUp), findsOneWidget);
    await _tap(tester, find.text(_l10n.reportsSortTextDown));
    await _apply(tester);
    expect(lastRun(server)['sort'], {'key': 'student', 'direction': 'desc'});

    // Now the key bears the column's name; "as usual" takes the order off.
    await tapControl(tester, 'Студент');
    await _tap(tester, _row(_l10n.reportsSortOwn));
    await _apply(tester);
    expect(lastRun(server)['sort'], isNull);
  });

  testWidgets('columns: the required one stays, own set is sent as none', (
    tester,
  ) async {
    final (:server, opened: _) = await pumpReports(tester, payments);
    await tapControl(tester, _l10n.reportsColumns);
    expect(find.text(_l10n.reportsColumnRequired), findsOneWidget);

    await _tap(tester, find.text(_l10n.reportsColumnsNone));
    await _tap(tester, _row('Дата оплаты'));
    await _apply(tester);
    expect(lastRun(server)['columns'], ['student', 'paidAt']);

    await tapControl(tester, _l10n.reportsColumnsCount(2));
    await _tap(tester, find.text(_l10n.reportsColumnsAll));
    await _apply(tester);
    expect(lastRun(server)['columns'], [
      'student',
      'amount',
      'paidAt',
      'comment',
    ]);

    await tapControl(tester, _l10n.reportsColumnsCount(4));
    await _tap(tester, find.text(_l10n.reportsColumnsDefault));
    await _apply(tester);
    expect(lastRun(server)['columns'], isEmpty);
  });

  testWidgets('period: this week with one tap, months for a month report', (
    tester,
  ) async {
    final (:server, opened: _) = await pumpReports(tester, payments);
    await tapControl(tester, '1–15 декабря 2026');
    await _tap(tester, find.text(_l10n.periodThisWeek));
    await _apply(tester);
    expect(
      lastRun(server)['period'],
      ReportPeriodPreset.thisWeek
          .applyTo(const ReportQuery(), ReportPeriodType.range)
          .toRequest()['period'],
    );
  });

  testWidgets('a month report offers this month and the last one', (
    tester,
  ) async {
    final (:server, opened: _) = await pumpReports(
      tester,
      const ReportScreen(link: ReportLink('debts')),
    );
    await tapControl(tester, '1–15 декабря 2026');
    expect(find.text(_l10n.periodThisWeek), findsNothing);
    await _tap(tester, find.text(_l10n.periodLastMonth));
    await _apply(tester);
    expect(
      lastRun(server)['period'],
      ReportPeriodPreset.lastMonth
          .applyTo(const ReportQuery(), ReportPeriodType.month)
          .toRequest()['period'],
    );
  });

  testWidgets('"Reset" keeps the search and drops the rest', (tester) async {
    final (:server, opened: _) = await pumpReports(
      tester,
      const ReportScreen(
        link: ReportLink(
          'debts',
          ReportQuery(
            filters: {'search': 'Али', 'onlyActive': true},
            sort: ReportSort('debt'),
          ),
        ),
      ),
    );
    expect(find.text('Только активные: ${_l10n.reportsYes}'), findsOneWidget);
    await _tap(tester, find.text(_l10n.filterReset));
    expect(lastRun(server)['filters'], {'search': 'Али'});
    expect(lastRun(server)['sort'], isNull);
    expect(find.widgetWithText(SearchField, 'Али'), findsOneWidget);
    expect(find.text(_l10n.filterReset), findsNothing);
  });

  group('download', () {
    testWidgets('a menu of two files, the same request in both', (
      tester,
    ) async {
      final shared = recordSharedFiles(tester);
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportScreen(
          link: ReportLink('payments', ReportQuery(groupBy: 'byDay')),
        ),
      );
      await _tap(tester, find.byTooltip(_l10n.reportsDownload));
      expect(find.text(_l10n.reportsExcel), findsOneWidget);
      await tester.tap(find.text(_l10n.reportsPdf));
      await pumpUntilShared(tester, shared);

      final request = server.requests.last;
      expect(request.path, '/Reports/payments/pdf');
      expect((request.data as Map)['groupBy'], 'byDay');
      expect(shared.single, startsWith('payments_'));
    });

    testWidgets('a refusal says why in the server words', (tester) async {
      await pumpReports(
        tester,
        payments,
        server: reportsServer(
          refuse: (request) => request.path.endsWith('/pdf')
              ? 'Для PDF слишком много столбцов'
              : null,
        ),
      );
      await _tap(tester, find.byTooltip(_l10n.reportsDownload));
      await tester.tap(find.text(_l10n.reportsPdf));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Для PDF слишком много столбцов'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
    });
  });
}
