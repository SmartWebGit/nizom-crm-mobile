import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/anchored_popup_route.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_nav_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_pressable_scale.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_standalone_pulse.dart';

import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

class _RectCanvas extends Fake implements Canvas {
  final List<(Rect rect, Color color)> drawn = [];

  @override
  void drawRect(Rect rect, Paint paint) => drawn.add((rect, paint.color));
}

class _StatefulProbe extends StatefulWidget {
  const _StatefulProbe({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_StatefulProbe> createState() => _StatefulProbeState();
}

class _StatefulProbeState extends State<_StatefulProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: 100, height: 40, child: Text('Probe'));
}

void main() {
  group('AppSegmentedBar', () {
    List<(Rect, Color)> paintBar(WidgetTester tester) {
      final paint = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byType(AppSegmentedBar),
          matching: find.byType(CustomPaint),
        ),
      );
      final canvas = _RectCanvas();
      paint.painter!.paint(canvas, const Size(200, AppSpacing.s2h));
      return canvas.drawn;
    }

    testWidgets(
      'grows smoothly from empty to populated without jumping to full width',
      (tester) async {
        Widget bar(int present, int unmarked) => _wrap(
          SizedBox(
            width: 200,
            child: AppSegmentedBar(
              emptyColor: Colors.blueGrey,
              segments: [
                (value: present, color: Colors.green),
                (value: unmarked, color: Colors.grey),
              ],
            ),
          ),
        );

        await tester.pumpWidget(bar(0, 0));
        await tester.pumpAndSettle();

        final track = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(AppSegmentedBar),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(track.color, Colors.blueGrey);
        expect(paintBar(tester), isEmpty);

        await tester.pumpWidget(bar(2, 2));
        await tester.pump(const Duration(milliseconds: 60));

        final mid = paintBar(tester);
        expect(mid, hasLength(2));
        final totalMidWidth = mid.fold<double>(
          0,
          (sum, entry) => sum + entry.$1.width,
        );
        // Must grow progressively from 0 toward 200 without snapping the last slice to 200.
        expect(totalMidWidth, greaterThan(0));
        expect(totalMidWidth, lessThan(190));

        await tester.pumpAndSettle();
        final settled = paintBar(tester);
        expect(settled, hasLength(2));
        expect(settled[0].$2.toARGB32(), Colors.green.toARGB32());
        expect(settled[0].$1.width, closeTo(100, 0.1));
        expect(settled[1].$2.toARGB32(), Colors.grey.toARGB32());
        expect(settled[1].$1.width, closeTo(100, 0.1));
      },
    );
  });

  group('AppPressableScale', () {
    testWidgets(
      'compresses on press, springs back, preserves child State, and calls onTap',
      (tester) async {
        var taps = 0;
        var inits = 0;
        await tester.pumpWidget(
          _wrap(
            AppPressableScale(
              onTap: () => taps++,
              child: _StatefulProbe(onInit: () => inits++),
            ),
          ),
        );

        final scaleTransform = find.descendant(
          of: find.byType(AppPressableScale),
          matching: find.byType(Transform),
        );
        expect(
          tester.widget<Transform>(scaleTransform).transform.storage[0],
          closeTo(1.0, 0.001),
        );
        expect(inits, 1);

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Probe')),
        );
        await tester.pump();
        await tester.pump(AppMotion.pressDown);

        final pressed = tester.widget<Transform>(scaleTransform);
        expect(pressed.transform.storage[0], closeTo(0.97, 0.005));
        expect(pressed.transform.storage[5], closeTo(0.97, 0.005));

        await gesture.up();
        await tester.pumpAndSettle();

        final settled = tester.widget<Transform>(scaleTransform);
        expect(settled.transform.storage[0], closeTo(1.0, 0.005));
        expect(taps, 1);
        // Keeping Transform mounted prevents remounting stateful descendants.
        expect(inits, 1);
      },
    );
  });

  group('Skeleton reduced motion', () {
    testWidgets('stops pulse tickers completely when disableAnimations is on', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(
        testApp(
          const Column(
            children: [
              SkeletonGroup(child: SkeletonBox(width: 80, height: 16)),
              SkeletonStandalonePulse(child: SizedBox(width: 80, height: 16)),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('AnchoredPopupRoute', () {
    testWidgets(
      'positions above low anchor, below high anchor, and honors RTL',
      (tester) async {
        Future<Rect> openAt({
          required Rect anchor,
          TextDirection direction = TextDirection.ltr,
          bool alignEnd = false,
        }) async {
          late BuildContext rootContext;
          await tester.pumpWidget(
            MaterialApp(
              builder: (_, child) =>
                  Directionality(textDirection: direction, child: child!),
              home: Builder(
                builder: (context) {
                  rootContext = context;
                  return const Scaffold(body: SizedBox.expand());
                },
              ),
            ),
          );
          Navigator.of(rootContext).push<void>(
            AnchoredPopupRoute<void>(
              anchor: anchor,
              reduced: true,
              barrierLabel: 'dismiss',
              inset: AppSpacing.screenH,
              alignEnd: alignEnd,
              width: 160,
              builder: (_) => const SizedBox(
                key: ValueKey('popup'),
                width: 160,
                height: 80,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final rect = tester.getRect(find.byKey(const ValueKey('popup')));
          Navigator.of(rootContext).pop();
          await tester.pumpAndSettle();
          return rect;
        }

        // Low anchor -> popup sits above anchor.
        final above = await openAt(
          anchor: const Rect.fromLTWH(100, 480, 60, 40),
        );
        expect(above.bottom, lessThanOrEqualTo(480));

        // High anchor -> popup flips below anchor.
        final below = await openAt(
          anchor: const Rect.fromLTWH(100, 40, 60, 40),
        );
        expect(below.top, greaterThanOrEqualTo(80));

        // RTL alignEnd aligns popup's left edge with anchor's left edge (end in RTL).
        final rtl = await openAt(
          anchor: const Rect.fromLTWH(200, 40, 60, 40),
          direction: TextDirection.rtl,
          alignEnd: true,
        );
        expect(rtl.left, closeTo(200, 1.0));
      },
    );
  });

  group('AppNavBar sound control', () {
    testWidgets('suppresses tap sound when playTapSound is false', (
      tester,
    ) async {
      var selected = 0;
      final played = recordSounds();
      await pumpApp(
        tester,
        AppNavBar(
          items: const [
            AppNavItem(
              label: 'Today',
              icon: LucideIcons.sun,
              selectedIcon: LucideIcons.sun,
            ),
            AppNavItem(
              label: 'Groups',
              icon: LucideIcons.users,
              selectedIcon: LucideIcons.users,
            ),
          ],
          selectedIndex: selected,
          playTapSound: false,
          onSelected: (index) => selected = index,
        ),
      );

      await tester.tap(find.byIcon(LucideIcons.users));
      await tester.pumpAndSettle();

      expect(selected, 1);
      expect(played, isNot(contains(AppSound.tap)));
    });
  });
}
