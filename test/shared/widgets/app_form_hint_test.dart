import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_form_hint.dart';

import '../../support/test_app.dart';

void main() {
  const text = 'Аванс выдаётся из кассы сразу и вычитается из зарплаты месяца';

  testWidgets('is small muted print in both themes', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await pumpApp(tester, const AppFormHint(text), theme: theme);
      final style = tester.widget<Text>(find.text(text)).style;
      expect(style?.fontSize, theme.textTheme.bodySmall?.fontSize);
      expect(style?.color, theme.colorScheme.onSurfaceVariant);
    }
  });

  testWidgets('a long hint goes on to the next line instead of being cut', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const Center(child: SizedBox(width: 200, child: AppFormHint(text))),
    );
    final paragraph = tester.renderObject<RenderBox>(find.text(text));
    final line = AppTheme.light.textTheme.bodySmall!;
    expect(
      paragraph.size.height,
      greaterThan(line.fontSize! * (line.height ?? 1) * 2),
    );
  });
}
