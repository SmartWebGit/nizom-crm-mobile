import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_flag.dart';
import 'package:nizom_crm_mobile/shared/widgets/language_menu_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _l10n = AppLocalizationsRu();

/// Puts the button in the top right corner of an empty screen, as the login screen does, and
/// hands back the container to read the language from.
Future<ProviderContainer> _pumpButton(
  WidgetTester tester, {
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const Scaffold(
          body: SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: LanguageMenuButton(),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return ProviderScope.containerOf(
    tester.element(find.byType(LanguageMenuButton)),
  );
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byType(LanguageMenuButton));
  await tester.pumpAndSettle();
}

void main() {
  group('LanguageMenuButton', () {
    testWidgets('closed: the flag, the short code and an arrow', (
      tester,
    ) async {
      await _pumpButton(tester);

      expect(find.text('RU'), findsOneWidget);
      expect(find.byType(LanguageFlag), findsOneWidget);
      expect(find.byIcon(LucideIcons.chevronDown), findsOneWidget);
      // The other languages are in the menu, not on the button.
      expect(find.text('TJ'), findsNothing);
      expect(find.text('EN'), findsNothing);
      expect(find.byType(PopupMenuItem<String>), findsNothing);
    });

    testWidgets('is a small key with a 44 tap area, not a panel', (
      tester,
    ) async {
      await _pumpButton(tester);

      final size = tester.getSize(find.byType(LanguageMenuButton));

      expect(size.height, AppSizes.minTouch);
      expect(size.width, lessThan(140));
    });

    testWidgets('has a name for screen readers', (tester) async {
      await _pumpButton(tester);

      expect(find.byTooltip(_l10n.language), findsOneWidget);
    });

    testWidgets('follows the language of the app', (tester) async {
      final container = await _pumpButton(tester);

      await container
          .read(localeProvider.notifier)
          .setLocale(const Locale('tg'));
      await tester.pump();

      expect(find.text('TJ'), findsOneWidget);
      expect(find.text('RU'), findsNothing);
    });

    testWidgets('opens a menu with every language: flag and its own name', (
      tester,
    ) async {
      await _pumpButton(tester);

      await _openMenu(tester);

      expect(find.byType(PopupMenuItem<String>), findsNWidgets(3));
      expect(find.text('Русский'), findsOneWidget);
      expect(find.text('Тоҷикӣ'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      // One flag on the button and one in each of the three rows.
      expect(find.byType(LanguageFlag), findsNWidgets(4));
    });

    testWidgets('marks only the current language with a check', (tester) async {
      await _pumpButton(tester);

      await _openMenu(tester);

      expect(find.byIcon(LucideIcons.check), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(PopupMenuItem<String>, 'Русский'),
          matching: find.byIcon(LucideIcons.check),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a pick switches the language and closes the menu', (
      tester,
    ) async {
      final container = await _pumpButton(tester);

      await _openMenu(tester);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(container.read(localeProvider).languageCode, 'en');
      expect(find.byType(PopupMenuItem<String>), findsNothing);
      expect(find.text('EN'), findsOneWidget);
    });

    testWidgets('draws and opens in the dark theme', (tester) async {
      await _pumpButton(tester, theme: AppTheme.dark);
      expect(tester.takeException(), isNull);

      await _openMenu(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Русский'), findsOneWidget);
    });
  });
}
