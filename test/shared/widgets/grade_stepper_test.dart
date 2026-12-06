import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';

/// What the stepper reported, and how many times a number was refused.
class _Probe {
  double? value;
  int rejected = 0;
}

Future<_Probe> _pump(WidgetTester tester, {int max = 10, int step = 1}) async {
  final probe = _Probe();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: StatefulBuilder(
            builder: (context, setState) => GradeStepper(
              value: probe.value,
              max: max,
              step: step,
              onChanged: (value) => setState(() => probe.value = value),
              onRejected: () => probe.rejected++,
              semanticLabel: 'grade',
              decreaseLabel: 'less',
              increaseLabel: 'more',
            ),
          ),
        ),
      ),
    ),
  );
  return probe;
}

Future<void> _tap(WidgetTester tester, IconData icon) async {
  await tester.tap(find.byIcon(icon));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('plus and minus move by the step and stop at the ends', (
    tester,
  ) async {
    final probe = await _pump(tester, max: 100, step: 5);

    // Nothing to take away from "no grade".
    await _tap(tester, LucideIcons.minus);
    expect(probe.value, isNull);

    await _tap(tester, LucideIcons.plus);
    expect(probe.value, 5);
    expect(find.text('5'), findsOneWidget);

    await _tap(tester, LucideIcons.minus);
    expect(probe.value, 0);
    // 0 is "no grade": the field shows its dash again.
    expect(find.text('0'), findsNothing);
  });

  testWidgets('a typed number above the top of the scale is refused', (
    tester,
  ) async {
    final probe = await _pump(tester);

    await tester.enterText(find.byType(TextField), '7');
    expect(probe.value, 7);

    await tester.enterText(find.byType(TextField), '11');
    await tester.pumpAndSettle();
    expect(probe.value, 7);
    expect(probe.rejected, 1);
    expect(find.text('7'), findsOneWidget);
  });
}
