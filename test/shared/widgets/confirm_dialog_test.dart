import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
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
    testWidgets('${entry.key}: card-colored dialog with a section-size title', (
      tester,
    ) async {
      final theme = entry.value;
      await _open(tester, theme: theme);

      final title = tester.widget<RichText>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == 'Sign out?',
          ),
        ),
      );
      expect(title.text.style?.fontSize, 20);

      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, theme.colorScheme.surfaceContainer);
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

    final filled = tester.widget<FilledButton>(
      find.descendant(
        of: find.widgetWithText(AppButton, 'Sign out'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(
      filled.style?.backgroundColor?.resolve({}),
      AppColors.dark.errorFill,
    );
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
