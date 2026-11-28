import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_swipe.dart';

/// Counts the sections the swipe asked for.
class _Moves {
  int next = 0;
  int previous = 0;
}

const _width = 400.0;

Future<_Moves> _pump(
  WidgetTester tester, {
  bool enabled = true,
  bool hasNext = true,
  bool hasPrevious = true,
  ValueNotifier<double>? progress,
  bool disableAnimations = false,
  Widget? child,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(_width, 800);
  addTearDown(tester.view.reset);

  final moves = _Moves();
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: const Size(_width, 800),
        disableAnimations: disableAnimations,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SectionSwipe(
          enabled: enabled,
          hasNext: hasNext,
          hasPrevious: hasPrevious,
          progress: progress,
          onNext: () => moves.next++,
          onPrevious: () => moves.previous++,
          child:
              child ??
              const ColoredBox(
                color: Color(0xFFFFFFFF),
                child: Center(child: Text('content')),
              ),
        ),
      ),
    ),
  );
  return moves;
}

final _content = find.text('content');

void main() {
  testWidgets('a flick to the left anywhere opens the next section', (
    tester,
  ) async {
    final moves = await _pump(tester);
    await tester.fling(_content, const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(moves.next, 1);
    expect(moves.previous, 0);
  });

  testWidgets('a flick to the right opens the previous section', (
    tester,
  ) async {
    final moves = await _pump(tester);
    await tester.fling(_content, const Offset(120, 0), 1000);
    await tester.pumpAndSettle();
    expect(moves.previous, 1);
  });

  testWidgets('a slow drag past a quarter of the width switches', (
    tester,
  ) async {
    final moves = await _pump(tester);
    await tester.timedDrag(
      _content,
      const Offset(-_width * 0.4, 0),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();
    expect(moves.next, 1);
  });

  testWidgets('a short slow drag puts everything back', (tester) async {
    final progress = ValueNotifier<double>(0);
    addTearDown(progress.dispose);
    final moves = await _pump(tester, progress: progress);

    final gesture = await tester.startGesture(tester.getCenter(_content));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-40, 0));
    await tester.pump();
    // The bar follows the finger: the next section is being pulled in.
    expect(progress.value, greaterThan(0));
    expect(tester.getCenter(_content).dx, lessThan(_width / 2));

    await tester.pump(const Duration(seconds: 2));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(moves.next, 0);
    expect(progress.value, 0);
    expect(tester.getCenter(_content).dx, _width / 2);
  });

  testWidgets('past the last section the swipe only gives a little', (
    tester,
  ) async {
    final progress = ValueNotifier<double>(0);
    addTearDown(progress.dispose);
    final moves = await _pump(tester, hasNext: false, progress: progress);

    final gesture = await tester.startGesture(tester.getCenter(_content));
    await gesture.moveBy(const Offset(-20, 0));
    await gesture.moveBy(const Offset(-200, 0));
    await tester.pump();
    expect(progress.value, lessThanOrEqualTo(SectionSwipe.edgeResistance));
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.fling(_content, const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(moves.next, 0);
  });

  testWidgets('switched off, the swipe is not caught', (tester) async {
    final moves = await _pump(tester, enabled: false);
    await tester.fling(_content, const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(moves.next, 0);
  });

  testWidgets(
    'with "remove animations" the content stays but the swipe works',
    (tester) async {
      final moves = await _pump(tester, disableAnimations: true);
      final gesture = await tester.startGesture(tester.getCenter(_content));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(tester.getCenter(_content).dx, _width / 2);
      await gesture.up();
      await tester.pumpAndSettle();

      await tester.fling(_content, const Offset(-120, 0), 1000);
      await tester.pumpAndSettle();
      expect(moves.next, 1);
    },
  );

  testWidgets('a horizontal list inside keeps its own swipe', (tester) async {
    final moves = await _pump(
      tester,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < 20; i++)
            SizedBox(width: 100, child: Text(i == 0 ? 'content' : 'item $i')),
        ],
      ),
    );
    await tester.fling(_content, const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(moves.next, 0);
  });
}
