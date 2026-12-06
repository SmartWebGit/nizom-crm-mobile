import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/confirm_dialog.dart';

/// Opens the dialog; the returned function reads what it answered (null while it is open).
Future<bool? Function()> _open(
  WidgetTester tester, {
  required ThemeData theme,
  bool danger = false,
}) async {
  bool? result;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      locale: const Locale('ru'),
      localizationsDelegates: AppLocales.delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showConfirmDialog(
              context,
              title: 'Sign out?',
              message: 'You will need to sign in again.',
              confirmLabel: 'Sign out',
              danger: danger,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return () => result;
}

void main() {
  for (final entry in {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
  }.entries) {
    testWidgets('${entry.key}: card-colored window with an 18/800 title', (
      tester,
    ) async {
      final theme = entry.value;
      await _open(tester, theme: theme);

      final title = tester.widget<Text>(find.text('Sign out?'));
      expect(title.style?.fontSize, 18);
      expect(title.style?.fontWeight, FontWeight.w800);

      final dialog = tester.widget<Dialog>(find.byType(Dialog));
      expect(
        dialog.backgroundColor ?? theme.dialogTheme.backgroundColor,
        theme.extension<AppColors>()!.card,
      );
    });
  }

  testWidgets('the confirm button is the app button, red when dangerous', (
    tester,
  ) async {
    await _open(tester, theme: AppTheme.dark, danger: true);

    final confirm = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Sign out'),
    );
    expect(confirm.variant, AppButtonVariant.danger);

    final back = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Отмена'),
    );
    expect(back.variant, AppButtonVariant.secondary);
  });

  testWidgets('returns true on confirm and false on cancel', (tester) async {
    var answer = await _open(tester, theme: AppTheme.light);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(answer(), isTrue);

    answer = await _open(tester, theme: AppTheme.light);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(answer(), isFalse);
  });
}
