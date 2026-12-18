import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';

import '../../support/test_app.dart';

/// Holding "−" / "+" of a stepper repeats the step (DESIGN.md, "Решения по компонентам").
void main() {
  Future<void> hold(WidgetTester tester, Finder key, int repeats) async {
    final gesture = await tester.startGesture(tester.getCenter(key));
    // The long press starts the steps: the first one at once, then one every holdRepeat.
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
    for (var i = 0; i < repeats; i++) {
      await tester.pump(AppMotion.holdRepeat);
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('holding "+" repeats; letting go adds no extra step', (
    tester,
  ) async {
    var value = 1;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppStepper(
          value: value,
          max: 24,
          onChanged: (next) => setState(() => value = next),
        ),
      ),
    );

    await hold(tester, find.byIcon(LucideIcons.plus), 4);
    expect(value, 6);

    // A plain tap is still one step.
    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    expect(value, 5);
  });

  testWidgets('holding a key that is off at the edge does nothing', (
    tester,
  ) async {
    var value = 24;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppStepper(
          value: value,
          max: 24,
          onChanged: (next) => setState(() => value = next),
        ),
      ),
    );

    await hold(tester, find.byIcon(LucideIcons.plus), 3);
    expect(value, 24);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the repeat stops at the end of the range', (tester) async {
    var value = 22;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => AppStepper(
          value: value,
          max: 24,
          onChanged: (next) => setState(() => value = next),
        ),
      ),
    );

    await hold(tester, find.byIcon(LucideIcons.plus), 6);
    expect(value, 24);
    expect(find.text('24'), findsOneWidget);
  });

  testWidgets('a grade key repeats too', (tester) async {
    double? value = 0;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) => GradeStepper(
          value: value,
          max: 100,
          step: 5,
          onChanged: (next) => setState(() => value = next),
          onRejected: () {},
          semanticLabel: 'grade',
          decreaseLabel: 'less',
          increaseLabel: 'more',
        ),
      ),
    );

    await hold(tester, find.byIcon(LucideIcons.plus), 3);
    expect(value, 20);
  });
}
