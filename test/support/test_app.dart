import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';

/// The app's frame around a widget under test: provider scope with [overrides], the light theme
/// (or [theme]), the three languages with [locale] (Russian by default). With [scaffold] the child
/// sits in a padded `Scaffold`, as a widget does on a screen; without it the child is the home
/// itself (a whole screen with its own `Scaffold`).
Widget testApp(
  Widget child, {
  ThemeData? theme,
  Locale locale = AppLocales.ru,
  List<Override> overrides = const [],
  bool scaffold = true,
}) {
  return ProviderScope(
    retry: noProviderRetry,
    overrides: overrides,
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      locale: locale,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocales.delegates,
      home: scaffold
          ? Scaffold(
              body: Padding(padding: const EdgeInsets.all(16), child: child),
            )
          : child,
    ),
  );
}

/// Pumps [testApp] and waits until animations and pending futures settle.
Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  Locale locale = AppLocales.ru,
  List<Override> overrides = const [],
  bool scaffold = true,
}) async {
  await tester.pumpWidget(
    testApp(
      child,
      theme: theme,
      locale: locale,
      overrides: overrides,
      scaffold: scaffold,
    ),
  );
  await tester.pumpAndSettle();
}
