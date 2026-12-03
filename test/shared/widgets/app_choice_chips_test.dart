import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

Widget _wrap(Widget child, {double width = 360}) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

const _options = [
  AppSelectOption(value: 'general', label: 'Общий'),
  AppSelectOption(value: 'praise', label: 'Похвала'),
  AppSelectOption(value: 'activity', label: 'Активность на уроке'),
];

void main() {
  testWidgets('every option is on screen and a tap picks it, nothing opens', (
    tester,
  ) async {
    final picked = <String>[];
    await tester.pumpWidget(
      _wrap(
        AppChoiceChips<String>(
          label: 'Категория',
          options: _options,
          value: 'general',
          onChanged: picked.add,
        ),
      ),
    );

    for (final option in _options) {
      expect(find.text(option.label), findsOneWidget);
    }
    await tester.tap(find.text('Похвала'));
    await tester.pumpAndSettle();

    expect(picked, ['praise']);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the picked option carries a check, not only a color', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AppChoiceChips<String>(
          label: 'Категория',
          options: _options,
          value: 'praise',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.byIcon(LucideIcons.check), findsOneWidget);
  });

  testWidgets('a long label on a narrow screen does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AppChoiceChips<String>(
          label: 'Категория',
          options: _options,
          value: 'activity',
          onChanged: (_) {},
        ),
        width: 150,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled: taps do nothing', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(
      _wrap(
        AppChoiceChips<String>(
          label: 'Категория',
          options: _options,
          value: 'general',
          onChanged: picked.add,
          enabled: false,
        ),
      ),
    );

    await tester.tap(find.text('Похвала'));
    expect(picked, isEmpty);
  });
}
