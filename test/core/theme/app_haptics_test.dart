import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/test_app.dart';

/// Records the `HapticFeedback.vibrate` calls the platform channel gets.
List<String?> _recordHaptics(WidgetTester tester) {
  final calls = <String?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add(call.arguments as String?);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}

const _tick = 'HapticFeedbackType.selectionClick';
const _light = 'HapticFeedbackType.lightImpact';
const _medium = 'HapticFeedbackType.mediumImpact';
const _heavy = 'HapticFeedbackType.heavyImpact';

void main() {
  testWidgets('the four vibrations of the team guide', (tester) async {
    final calls = _recordHaptics(tester);

    await AppHaptics.tick();
    await AppHaptics.press();
    expect(calls, [_tick, _light]);

    calls.clear();
    await tester.runAsync(AppHaptics.success);
    expect(calls, [_medium, _light]);

    calls.clear();
    await tester.runAsync(AppHaptics.error);
    expect(calls, [_heavy, _heavy]);
  });

  testWidgets('a filled button presses, an outline button ticks', (
    tester,
  ) async {
    final calls = _recordHaptics(tester);
    await pumpApp(
      tester,
      Column(
        children: [
          AppButton(label: 'Main', onPressed: () {}),
          AppButton(
            label: 'Other',
            variant: AppButtonVariant.outline,
            onPressed: () {},
          ),
        ],
      ),
    );

    await tester.tap(find.text('Main'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();

    expect(calls, [_light, _tick]);
  });
}
