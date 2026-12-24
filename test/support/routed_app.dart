import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';

/// A screen opened by the widget under test: where it went and what it passed along.
typedef OpenedRoute = ({String location, Object? extra});

/// Pumps [child] as the first screen of an app with a router, where every other location is an empty
/// screen. The returned list fills with the screens the child opens, in order.
Future<List<OpenedRoute>> pumpRoutedApp(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  bool scaffold = true,
}) async {
  final opened = <OpenedRoute>[];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => scaffold ? Scaffold(body: child) : child,
      ),
      GoRoute(
        path: '/:rest(.*)',
        redirect: (_, state) {
          opened.add((location: '${state.uri}', extra: state.extra));
          return null;
        },
        builder: (_, _) => const Scaffold(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: noProviderRetry,
      overrides: overrides,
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
  return opened;
}
