import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_analytics_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_attention_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/report_screen.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/screens/reports_screen.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'reports_fixtures.dart';

final _l10n = AppLocalizationsRu();

Future<FakeHttpAdapter> _pump(WidgetTester tester, Widget screen) async {
  final adapter = FakeHttpAdapter((options) async {
    final path = options.path;
    if (path == '/Reports/catalog') return jsonBody(catalogBody);
    if (path.endsWith('/run')) return jsonBody(runBody);
    if (path == '/Reports/analytics') return jsonBody(analyticsBody);
    if (path == '/Reports/attention') return jsonBody(attentionBody);
    return jsonBody({'statusCode': 404}, statusCode: 404);
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    screen,
    scaffold: false,
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      isReadOnlyProvider.overrideWithValue(false),
      currentRoleProvider.overrideWithValue(Role.manager),
      centerIdFilterProvider.overrideWithValue(null),
    ],
  );
  return adapter;
}

void main() {
  testWidgets('the list: analytics, attention, then the catalog by section', (
    tester,
  ) async {
    await _pump(tester, const ReportsScreen());

    expect(find.text(_l10n.reportsAnalyticsTitle), findsOneWidget);
    expect(find.text(_l10n.reportsAttentionTitle), findsOneWidget);
    expect(find.text('Финансы'), findsOneWidget);
    expect(find.text('Платежи'), findsOneWidget);
    expect(find.text('Долги студентов'), findsOneWidget);
  });

  testWidgets('a report: period, filters, Excel, summary and row cards', (
    tester,
  ) async {
    final adapter = await _pump(
      tester,
      const ReportScreen(link: ReportLink('payments')),
    );

    final run = adapter.requests.firstWhere((r) => r.path.endsWith('/run'));
    expect(run.path, '/Reports/payments/run');
    expect(find.text('1–15 декабря 2026'), findsOneWidget);
    expect(find.text(_l10n.reportsFilters), findsOneWidget);
    expect(find.text(_l10n.reportsExcel), findsOneWidget);
    expect(find.text('Всего оплат'), findsOneWidget);
    expect(find.text('Фаридун Эшонов'), findsOneWidget);
    expect(find.text('Проведён'), findsOneWidget);
    expect(find.text(formatTjs(1000)), findsOneWidget);
  });

  testWidgets('a report the catalog does not have is "not available"', (
    tester,
  ) async {
    await _pump(tester, const ReportScreen(link: ReportLink('salary')));
    expect(find.text(_l10n.reportsNotFound), findsOneWidget);
  });

  testWidgets('analytics: the card with its change and the chart lines', (
    tester,
  ) async {
    final adapter = await _pump(tester, const ReportAnalyticsScreen());

    expect(adapter.requests.single.path, '/Reports/analytics');
    expect(find.text('Доход'), findsWidgets);
    expect(find.text(formatTjs(12000)), findsOneWidget);
    expect(find.text('+20 %'), findsOneWidget);
    expect(find.text('Доход по курсам'), findsOneWidget);
    expect(find.text('Английский'), findsOneWidget);
  });

  testWidgets('attention: the items with their counts', (tester) async {
    await _pump(tester, const ReportAttentionScreen());

    expect(find.text('Долги старше 30 дней'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Маленькие группы'), findsOneWidget);
  });
}
