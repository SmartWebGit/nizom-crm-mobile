import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/pressable_scale.dart';

Widget _host({bool enabled = true, bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(
        body: Center(
          child: PressableScale(
            enabled: enabled,
            child: const SizedBox(width: 100, height: 48),
          ),
        ),
      ),
    ),
  );
}

AnimatedScale _animated(WidgetTester tester) =>
    tester.widget<AnimatedScale>(find.byType(AnimatedScale));

void main() {
  testWidgets('shrinks while pressed and returns on release', (tester) async {
    await tester.pumpWidget(_host());
    expect(_animated(tester).scale, 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableScale)),
    );
    await tester.pump();
    expect(_animated(tester).scale, AppMotion.pressedScale);

    await gesture.up();
    await tester.pump();
    expect(_animated(tester).scale, 1);
  });

  testWidgets('returns when the finger drags away (scrolling)', (tester) async {
    await tester.pumpWidget(_host());
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableScale)),
    );
    await tester.pump();
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(_animated(tester).scale, 1);
    await gesture.up();
  });

  testWidgets('disabled gives no feedback', (tester) async {
    await tester.pumpWidget(_host(enabled: false));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableScale)),
    );
    await tester.pump();
    expect(_animated(tester).scale, 1);
    await gesture.up();
  });

  testWidgets('no animation when the system turns animations off', (
    tester,
  ) async {
    await tester.pumpWidget(_host(disableAnimations: true));
    expect(_animated(tester).duration, Duration.zero);
  });
}
