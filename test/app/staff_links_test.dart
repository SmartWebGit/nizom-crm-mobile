import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/app/staff_routes.dart';
import 'package:nizom_crm_mobile/app/staff_settings_routes.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/center/selected_center_provider.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/navigation/close_and_push.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/screens/cash_control_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/screens/sms_screen.dart';
import 'package:nizom_crm_mobile/features/sms/presentation/sms_tab.dart';

import '../support/fake_http_adapter.dart';

void main() {
  /// The staff routes over an empty home, a Manager signed in; every list is empty.
  Future<(GoRouter, FakeHttpAdapter)> open(
    WidgetTester tester,
    String location,
  ) async {
    final root = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        ...staffScreenRoutes(root),
        ...staffSettingsRoutes(root),
      ],
    );
    addTearDown(router.dispose);
    final adapter = FakeHttpAdapter(
      (_) async => jsonBody({
        'pageNumber': 1,
        'pageSize': 12,
        'totalPages': 1,
        'totalRecords': 0,
        'data': <Object>[],
      }),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noProviderRetry,
        overrides: [
          dioProvider.overrideWithValue(fakeDio(adapter)),
          isReadOnlyProvider.overrideWithValue(false),
          currentRoleProvider.overrideWithValue(Role.manager),
          centerIdFilterProvider.overrideWithValue(null),
          effectiveCenterIdProvider.overrideWithValue(3),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light,
          locale: AppLocales.ru,
          supportedLocales: AppLocales.supported,
          localizationsDelegates: AppLocales.delegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push(location));
    await tester.pumpAndSettle();
    return (router, adapter);
  }

  testWidgets("a cancellation's link opens that day's cancellations at once", (
    tester,
  ) async {
    final (router, adapter) = await open(
      tester,
      '/cash-control?tab=corrections&from=2026-12-05&to=2026-12-05',
    );
    expect(find.byType(CashControlScreen), findsOneWidget);
    final corrections = adapter.requests.where(
      (r) => r.path.contains('corrections'),
    );
    // One request, for that day: the default month is never asked for.
    expect(corrections, hasLength(1));
    expect(corrections.single.queryParameters['from'], contains('2026-12-05'));
    expect(corrections.single.queryParameters['to'], contains('2026-12-05'));

    // Another notification while the screen is open shows its own day.
    unawaited(
      router.pushReplacement('/cash-control?from=2026-12-07&to=2026-12-07'),
    );
    await tester.pumpAndSettle();
    expect(
      adapter.requests.last.queryParameters['from'],
      contains('2026-12-07'),
    );
  });

  testWidgets('the low SMS balance opens the balance tab', (tester) async {
    final (_, adapter) = await open(tester, AppRoutes.smsBalance);
    final screen = tester.widget<SmsScreen>(find.byType(SmsScreen));
    expect(screen.initialTab, SmsTab.balance);
    expect(
      adapter.requests.map((r) => r.path),
      contains('/sms/balance/transactions'),
    );
  });

  testWidgets('an unknown tab or a broken day opens the screen as usual', (
    tester,
  ) async {
    await open(tester, '/cash-control?tab=nope&from=abc');
    final screen = tester.widget<CashControlScreen>(
      find.byType(CashControlScreen),
    );
    expect(screen.initialTab, isNull);
    expect(screen.initialPeriod, isNull);
  });

  testWidgets('a link home closes everything over it', (tester) async {
    final (router, _) = await open(tester, '/cash-control');
    closeAndPush(router, AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(CashControlScreen), findsNothing);
  });

  test('a period of a link: one day, a range, nothing', () {
    expect(
      FinancePeriod.fromLink(from: '2026-12-05'),
      FinancePeriod.custom(
        from: DateTime(2026, 12, 5),
        to: DateTime(2026, 12, 5),
      ),
    );
    expect(FinancePeriod.fromLink(to: '2026-12-05'), isNull);
    expect(FinancePeriod.fromLink(from: 'soon', to: '2026-12-05'), isNull);
  });
}
