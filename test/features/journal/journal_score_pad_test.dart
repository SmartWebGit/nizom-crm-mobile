import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_score_pad.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

void main() {
  testWidgets('digits build the score, "C" and erase take it back', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    double? value;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => JournalScorePad(
              value: value,
              max: 100,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );

    Future<void> press(String label) async {
      await tester.tap(find.widgetWithText(AppButton, label));
      await tester.pumpAndSettle();
    }

    await press('8');
    await press('5');
    expect(value, 85);

    await tester.tap(find.byIcon(LucideIcons.delete));
    await tester.pumpAndSettle();
    expect(value, 8);

    await press('C');
    expect(value, 0);

    await press('90');
    expect(value, 90);

    // 905 is not a score: refused with a word about the scale.
    await press('5');
    expect(value, 90);
    expect(tester.takeException(), isNull);
    // The toast leaves by itself.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
