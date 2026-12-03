import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_drag.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_pages.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_position.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

const _width = 400.0;

/// Three sections wired as in `AppShell`, without the router. The router's branches are in another
/// order than the bar, and one branch is not in the bar at all.
class _Host extends StatefulWidget {
  const _Host({super.key, this.enabled = true, this.first});

  final bool enabled;

  /// What the first section shows instead of its list.
  final Widget? first;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with SingleTickerProviderStateMixin {
  static const order = [0, 2, 3];

  late final position = SectionPosition(
    vsync: this,
    initial: 0,
    onStill: () => still++,
  );
  int selected = 0;
  int still = 0;

  void open(int index, [double? velocity]) {
    position.glideTo(
      index,
      velocity: velocity,
      instant: MediaQuery.disableAnimationsOf(context),
    );
    setState(() => selected = index);
  }

  @override
  void dispose() {
    position.dispose();
    super.dispose();
  }

  Widget _list(String name) => ListView(
    children: [
      for (var i = 0; i < 60; i++)
        SizedBox(height: 40, child: Center(child: Text('$name $i'))),
    ],
  );

  @override
  Widget build(BuildContext context) => SectionDrag(
    position: position,
    selected: selected,
    count: order.length,
    enabled: widget.enabled,
    onOpen: open,
    child: SectionScope(
      position: position,
      order: order,
      child: SectionPages(
        currentIndex: order[selected],
        children: [
          widget.first ?? _list('today'),
          const Text('hidden branch'),
          _list('groups'),
          _list('salary'),
        ],
      ),
    ),
  );
}

Future<_HostState> _pump(
  WidgetTester tester, {
  bool enabled = true,
  bool disableAnimations = false,
  Widget? first,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(_width, 800);
  addTearDown(tester.view.reset);
  final key = GlobalKey<_HostState>();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: AppLocales.ru,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocales.delegates,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: disableAnimations),
          child: Scaffold(
            body: _Host(key: key, enabled: enabled, first: first),
          ),
        ),
      ),
    ),
  );
  return key.currentState!;
}

/// Puts a finger down and starts a drag (the first move only beats the touch slop).
Future<TestGesture> _drag(WidgetTester tester, double by) async {
  final gesture = await tester.startGesture(const Offset(200, 400));
  await gesture.moveBy(Offset(by.sign * 20, 0));
  await gesture.moveBy(Offset(by, 0));
  await tester.pump();
  return gesture;
}

/// Lets go without any speed.
Future<void> _release(WidgetTester tester, TestGesture gesture) async {
  await tester.pump(const Duration(seconds: 2));
  await gesture.up();
}

/// Lets a glide end. Not `pumpAndSettle`: a skeleton pulses for as long as it is shown.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

double _left(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dx;

void main() {
  testWidgets('both sections move one to one with the finger', (tester) async {
    final host = await _pump(tester);
    host.open(1);
    await tester.pumpAndSettle();
    final groups = _left(tester, 'groups 0');
    host.open(0);
    await tester.pumpAndSettle();
    final today = _left(tester, 'today 0');

    final gesture = await _drag(tester, -120);

    expect(_left(tester, 'today 0'), moreOrLessEquals(today - 120));
    expect(_left(tester, 'groups 0'), moreOrLessEquals(groups + _width - 120));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a section never opened shows a skeleton under the finger', (
    tester,
  ) async {
    await _pump(tester);
    final gesture = await _drag(tester, -120);
    expect(find.byType(SkeletonList), findsOneWidget);

    await _release(tester, gesture);
    await _settle(tester);
    expect(find.byType(SkeletonList), findsNothing);
    expect(find.text('groups 0'), findsOneWidget);
  });

  testWidgets('a short slow drag glides back', (tester) async {
    final host = await _pump(tester);
    final gesture = await _drag(tester, -60);
    expect(host.position.value, greaterThan(0));
    await _release(tester, gesture);
    await _settle(tester);
    expect(host.selected, 0);
    expect(host.position.value, 0);
  });

  testWidgets('a slow drag past a quarter of the width opens', (tester) async {
    final host = await _pump(tester);
    final gesture = await _drag(tester, -_width * 0.3);
    await _release(tester, gesture);
    await _settle(tester);
    expect(host.selected, 1);
    expect(host.position.value, 1);
  });

  testWidgets('a flick opens at any distance, both ways', (tester) async {
    final host = await _pump(tester);
    await tester.flingFrom(const Offset(300, 400), const Offset(-60, 0), 1000);
    await _settle(tester);
    expect(host.selected, 1);

    await _settle(tester);
    await tester.flingFrom(const Offset(100, 400), const Offset(60, 0), 1000);
    await tester.pumpAndSettle();
    expect(host.selected, 0);
  });

  testWidgets('past the first and last section it only gives a little', (
    tester,
  ) async {
    final host = await _pump(tester);
    final gesture = await _drag(tester, 200);
    expect(host.position.value, lessThan(0));
    expect(host.position.value, greaterThan(-SectionDrag.edgeResistance));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(host.selected, 0);
    expect(host.position.value, 0);
  });

  testWidgets('the glide never overshoots', (tester) async {
    final host = await _pump(tester);
    host.open(1, 12);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      expect(host.position.value, inInclusiveRange(0, 1));
    }
    expect(host.position.value, 1);
  });

  testWidgets('a finger takes a gliding section from where it is', (
    tester,
  ) async {
    final host = await _pump(tester);
    host.open(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final caught = host.position.value;
    expect(caught, inExclusiveRange(0.05, 0.95));

    // The section still gliding in takes no touches, so the drag begins at once.
    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(20, 0));
    await gesture.moveBy(const Offset(8, 0));
    await tester.pump();
    expect(host.position.value, moreOrLessEquals(caught - 28 / _width));
    await gesture.up();
    await _settle(tester);
  });

  testWidgets('a tap or a vertical scroll does not disturb a glide', (
    tester,
  ) async {
    final host = await _pump(tester);
    host.open(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final before = host.position.value;

    await tester.tapAt(const Offset(200, 400));
    await tester.pump(const Duration(milliseconds: 16));

    // Still moving at speed: one frame later it is well ahead.
    expect(host.position.value - before, greaterThan(0.03));
    await _settle(tester);
    expect(host.still, 1);
  });

  testWidgets('a tap that trembles mid-glide does not turn it back', (
    tester,
  ) async {
    final host = await _pump(tester);
    host.open(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(2, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await _settle(tester);
    expect(host.selected, 1);
    expect(host.position.value, 1);
  });

  testWidgets('quick taps one after another move without a jump', (
    tester,
  ) async {
    final host = await _pump(tester);
    var last = host.position.value;
    for (final next in [1, 2, 0, 1]) {
      host.open(next);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect((host.position.value - last).abs(), lessThan(0.45));
        last = host.position.value;
      }
    }
    await _settle(tester);
    expect(host.position.value, 1);
  });

  testWidgets('arriving is told once, an interrupted glide is not', (
    tester,
  ) async {
    final host = await _pump(tester);
    host.open(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    host.open(2);
    await tester.pump(const Duration(milliseconds: 16));
    expect(host.still, 0);
    await _settle(tester);
    expect(host.still, 1);
  });

  testWidgets('a section keeps its scroll', (tester) async {
    final host = await _pump(tester);
    await tester.drag(find.text('today 5'), const Offset(0, -800));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(find.text('today 25')).dy;

    host.open(2);
    await tester.pumpAndSettle();
    expect(find.text('today 25'), findsNothing);
    host.open(0);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('today 25')).dy, before);
    expect(find.text('hidden branch'), findsNothing);
  });

  testWidgets('a horizontal list inside keeps its own swipe', (tester) async {
    final host = await _pump(
      tester,
      first: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < 20; i++)
            SizedBox(width: 100, child: Text('item $i')),
        ],
      ),
    );
    await tester.flingFrom(const Offset(300, 400), const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(host.selected, 0);
  });

  testWidgets('switched off, the swipe is not caught', (tester) async {
    final host = await _pump(tester, enabled: false);
    await tester.flingFrom(const Offset(300, 400), const Offset(-120, 0), 1000);
    await tester.pumpAndSettle();
    expect(host.selected, 0);
    expect(host.position.value, 0);
  });

  testWidgets('with "remove animations" nothing slides but the swipe works', (
    tester,
  ) async {
    final host = await _pump(tester, disableAnimations: true);
    final gesture = await _drag(tester, -120);
    expect(host.position.value, 0);
    await _release(tester, gesture);
    await tester.pump();
    expect(host.selected, 1);
    expect(host.position.value, 1);
  });
}
