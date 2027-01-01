import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/router/app_route_pages.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_page_transitions.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/theme/reduced_motion_page_transitions.dart';

void main() {
  group('AppMotion', () {
    test('staggerDelay decays organically and clamps past staggerCount', () {
      final delays = [
        for (var i = 0; i < AppMotion.staggerCount; i++)
          AppMotion.staggerDelay(i).inMilliseconds,
      ];
      expect(delays.first, 0);
      for (var i = 1; i < delays.length; i++) {
        expect(delays[i], greaterThan(delays[i - 1]));
      }
      // Step gaps narrow over the cascade so it reads as a wave, not a metronome.
      expect(delays[5] - delays[4], lessThan(delays[1] - delays[0]));
      expect(
        AppMotion.staggerDelay(20),
        AppMotion.staggerDelay(AppMotion.staggerCount - 1),
      );
    });

    test('spring helper settles cleanly to target', () {
      for (final description in [
        AppMotion.tactileSpring,
        AppMotion.controlSpring,
        AppMotion.sectionSpring,
      ]) {
        final sim = AppMotion.spring(description, from: 0, to: 1);
        expect(sim.x(0), 0);
        expect(sim.isDone(1.0), isTrue);
        expect(sim.x(1.0), 1.0);
      }
    });

    test('popCurve keeps delicate micro-overshoot within 1.015..1.035', () {
      var peak = 0.0;
      for (var i = 0; i <= 200; i++) {
        final v = AppMotion.popCurve.transform(i / 200);
        if (v > peak) peak = v;
      }
      expect(peak, inInclusiveRange(1.015, 1.035));
    });
  });

  group('Route transitions', () {
    test('ReducedMotionPageTransitionsBuilder forwards inner durations', () {
      const inner = AppPageTransitionsBuilder();
      const wrapped = ReducedMotionPageTransitionsBuilder(inner);
      expect(wrapped.transitionDuration, AppMotion.routeEnter);
      expect(wrapped.reverseTransitionDuration, AppMotion.routeExit);
      expect(wrapped.delegatedTransition, isNotNull);
    });

    testWidgets('Android push uses AppPageTransitionsBuilder and skips under '
        'reduced motion', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light.copyWith(platform: TargetPlatform.android),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const Text('second')),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('second'), findsOneWidget);
      await tester.pumpAndSettle();

      // Reduced motion: skips visual transition on push.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      Navigator.of(tester.element(find.text('second'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets(
      'iOS skips programmatic push under reduced motion but keeps native '
      'swipe-back gesture active',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        key: ValueKey('second-page'),
                        body: Center(child: Text('second')),
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        // Programmatic push snaps straight into place (x == 0, no slide).
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('second-page'))).dx,
          0,
        );
        await tester.pumpAndSettle();

        // Native iOS edge swipe-back tracks the finger and pops the route.
        final gesture = await tester.startGesture(const Offset(5, 300));
        await gesture.moveBy(const Offset(240, 0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('second-page'))).dx,
          greaterThan(100),
        );

        await gesture.moveBy(const Offset(300, 0));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('second-page')), findsNothing);
        expect(find.text('open'), findsOneWidget);
      },
    );

    testWidgets('appFadeThroughPage uses zero duration under reduced motion', (
      tester,
    ) async {
      late Duration normalDuration;
      late Duration reducedDuration;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              normalDuration = appFadeThroughPage<void>(
                context: context,
                key: const ValueKey('a'),
                child: const SizedBox.shrink(),
              ).transitionDuration;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(normalDuration, AppMotion.fadeThroughEnter);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              reducedDuration = appFadeThroughPage<void>(
                context: context,
                key: const ValueKey('b'),
                child: const SizedBox.shrink(),
              ).transitionDuration;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(reducedDuration, Duration.zero);
    });
  });
}
