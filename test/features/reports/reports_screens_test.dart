import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_analytics_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_attention_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/reports_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/report_entry_tile.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

import 'support/pump_reports.dart';

final _l10n = AppLocalizationsRu();

Finder _tile(String title) => find.widgetWithText(ReportEntryTile, title);
Finder _chip(String label) => find.widgetWithText(FilterChipKey, label);

void main() {
  group('the list', () {
    testWidgets('analytics, attention, then the catalog by section', (
      tester,
    ) async {
      await pumpReports(tester, const ReportsScreen());

      expect(_tile(_l10n.reportsAnalyticsTitle), findsOneWidget);
      expect(_tile(_l10n.reportsAttentionTitle), findsOneWidget);
      expect(_chip('Финансы'), findsOneWidget);
      expect(_chip('Студенты'), findsOneWidget);
      expect(_tile('Платежи'), findsOneWidget);
      expect(_tile('Долги студентов'), findsOneWidget);
      expect(find.text(_l10n.reportsKindMonth), findsOneWidget);
    });

    testWidgets('a section leaves only its reports, a second tap all', (
      tester,
    ) async {
      await pumpReports(tester, const ReportsScreen());

      await tester.tap(_chip('Студенты'));
      await tester.pumpAndSettle();
      expect(_tile('Долги студентов'), findsOneWidget);
      expect(_tile('Платежи'), findsNothing);
      expect(_tile(_l10n.reportsAnalyticsTitle), findsNothing);

      await tester.tap(_chip('Студенты'));
      await tester.pumpAndSettle();
      expect(_tile('Платежи'), findsOneWidget);
      expect(_tile(_l10n.reportsAnalyticsTitle), findsOneWidget);
    });

    testWidgets('the search goes by a part of the name', (tester) async {
      await pumpReports(tester, const ReportsScreen());

      await tester.enterText(find.byType(SearchField), 'долги');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_tile('Долги студентов'), findsOneWidget);
      expect(_tile('Платежи'), findsNothing);

      await tester.enterText(find.byType(SearchField), 'ничего такого');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.reportsSearchEmpty), findsOneWidget);
    });
  });

  group('a report', () {
    testWidgets('period, filters, summary and row cards', (tester) async {
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportScreen(link: ReportLink('payments')),
      );

      final run = server.requests.firstWhere((r) => r.path.endsWith('/run'));
      expect(run.path, '/Reports/payments/run');
      expect(_chip('1–15 декабря 2026'), findsOneWidget);
      expect(_chip(_l10n.reportsFilters), findsOneWidget);
      expect(_chip(_l10n.reportsDetailed), findsOneWidget);
      expect(_chip(_l10n.groupsSortTitle), findsOneWidget);
      expect(_chip(_l10n.reportsColumns), findsOneWidget);
      expect(find.text('Всего оплат'), findsOneWidget);
      expect(find.text('Фаридун Эшонов'), findsOneWidget);
      expect(find.text('Проведён'), findsOneWidget);
      expect(find.text(formatTjs(1000)), findsOneWidget);
    });

    testWidgets('a row about a student opens their card', (tester) async {
      final (server: _, :opened) = await pumpReports(
        tester,
        const ReportScreen(link: ReportLink('payments')),
      );
      // The second row leads nowhere: the server named no student.
      await tester.tap(find.text('Мадина Каримова'));
      await tester.pumpAndSettle();
      expect(opened, isEmpty);

      await tester.tap(find.text('Фаридун Эшонов'));
      await tester.pumpAndSettle();
      expect(opened.single.location, AppRoutes.studentCard(5));
    });

    testWidgets('a filter from a link is in sight, its cross takes it off', (
      tester,
    ) async {
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportScreen(
          link: ReportLink(
            'payments',
            ReportQuery(
              filters: {
                'method': ['cash'],
              },
            ),
          ),
        ),
      );
      expect(_chip(_l10n.reportsFiltersCount(1)), findsOneWidget);
      expect(lastRun(server)['filters'], {
        'method': ['cash'],
      });

      await tester.tap(_chip('Способ оплаты: Наличные'));
      await tester.pumpAndSettle();
      expect(_chip('Способ оплаты: Наличные'), findsNothing);
      expect(lastRun(server)['filters'], isEmpty);
    });

    testWidgets('a report by name has the search over the rows', (
      tester,
    ) async {
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportScreen(link: ReportLink('debts')),
      );
      await tester.enterText(find.byType(SearchField), 'Али');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(lastRun(server)['filters'], {'search': 'Али'});
      // It is told by the field, not by a chip.
      expect(find.textContaining('Имя или телефон:'), findsNothing);
      expect(_chip(_l10n.reportsFilters), findsOneWidget);
    });

    testWidgets('grouping takes the picked columns and order off', (
      tester,
    ) async {
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportScreen(
          link: ReportLink('payments', ReportQuery(columns: ['student'])),
        ),
      );
      expect(_chip(_l10n.reportsColumnsCount(1)), findsOneWidget);

      await tapControl(tester, _l10n.reportsDetailed);
      await tester.tap(find.text('По дням'));
      await tester.pumpAndSettle();
      expect(lastRun(server)['groupBy'], 'byDay');
      expect(lastRun(server)['columns'], isEmpty);
      // The grouping has one column, always shown: nothing to pick from.
      expect(_chip(_l10n.reportsColumns), findsNothing);
    });

    testWidgets('one the catalog does not have is "not available"', (
      tester,
    ) async {
      await pumpReports(tester, const ReportScreen(link: ReportLink('salary')));
      expect(find.text(_l10n.reportsNotFound), findsOneWidget);
      expect(find.byTooltip(_l10n.reportsDownload), findsNothing);
    });
  });

  group('analytics', () {
    testWidgets('the figures by group and the charts', (tester) async {
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportAnalyticsScreen(),
      );

      expect(server.requests.single.path, '/Reports/analytics');
      expect(find.text(_l10n.reportsGroupMoney), findsOneWidget);
      expect(find.text(formatTjs(12000)), findsOneWidget);
      expect(find.text('+${formatPercent(20)}'), findsOneWidget);
      expect(find.text('Доход и расход'), findsOneWidget);
      expect(find.byType(AppColumnsChart), findsOneWidget);
      expect(find.text(formatSignedTjs(1500 - 300)), findsOneWidget);
      expect(find.text('Доход по курсам'), findsOneWidget);
      expect(find.text('Английский'), findsOneWidget);
    });

    testWidgets('an Admin sees no difference: salaries are not in it', (
      tester,
    ) async {
      await pumpReports(
        tester,
        const ReportAnalyticsScreen(),
        role: Role.admin,
      );
      expect(find.text(_l10n.moneyFlowPeriod), findsOneWidget);
      expect(find.text(formatSignedTjs(1500 - 300)), findsNothing);
      expect(
        find.text('${_l10n.moneyFlowExpenseNoSalary} ${formatTjs(300)}'),
        findsOneWidget,
      );
    });

    testWidgets('its page comes as a PDF at once', (tester) async {
      final shared = recordSharedFiles(tester);
      final (:server, opened: _) = await pumpReports(
        tester,
        const ReportAnalyticsScreen(),
      );
      await tester.tap(find.byTooltip(_l10n.reportsDownload));
      await pumpUntilShared(tester, shared);
      expect(server.requests.last.path, '/Reports/analytics/pdf');
      expect(shared.single, startsWith('analytics_'));
    });
  });

  testWidgets('attention: the items with their counts', (tester) async {
    await pumpReports(tester, const ReportAttentionScreen());

    expect(find.text('Долги старше 30 дней'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Маленькие группы'), findsOneWidget);
  });
}
