import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/navigation/tab_direction.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_stack.dart';

/// Two sections, "home" with a scrollable list, switched by [index].
Widget _app(ValueNotifier<int> index, {bool disableAnimations = false}) {
  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: ValueListenableBuilder<int>(
        valueListenable: index,
        builder: (_, current, _) => SectionStack(
          currentIndex: current,
          children: [
            ListView(
              children: [
                for (var i = 0; i < 60; i++)
                  SizedBox(height: 40, child: Text('home $i')),
              ],
            ),
            const Align(alignment: Alignment.topLeft, child: Text('profile')),
          ],
        ),
      ),
    ),
  );
}

/// Switches to "profile" and stops halfway through the motion.
Future<void> _switchHalfway(
  WidgetTester tester,
  ValueNotifier<int> index,
) async {
  index.value = 1;
  await tester.pump();
  await tester.pump(AppMotion.tab ~/ 2);
}

double _left(WidgetTester tester) => tester.getTopLeft(find.text('profile')).dx;

void main() {
  tearDown(() => TabDirection.value = 1);

  testWidgets('a section further along the bar comes in from the right', (
    tester,
  ) async {
    final index = ValueNotifier(0);
    TabDirection.between(0, 2);
    await tester.pumpWidget(_app(index));
    await _switchHalfway(tester, index);

    expect(_left(tester), greaterThan(0));

    await tester.pumpAndSettle();
    expect(find.text('profile'), findsOneWidget);
    expect(find.text('home 0'), findsNothing);
    expect(_left(tester), 0);
  });

  testWidgets('a section behind comes in from the left', (tester) async {
    final index = ValueNotifier(0);
    TabDirection.between(2, 0);
    await tester.pumpWidget(_app(index));
    await _switchHalfway(tester, index);

    expect(_left(tester), lessThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('with "remove animations" the section switches without sliding', (
    tester,
  ) async {
    final index = ValueNotifier(0);
    await tester.pumpWidget(_app(index, disableAnimations: true));
    index.value = 1;
    await tester.pump();

    expect(_left(tester), 0);
    expect(find.text('home 0'), findsNothing);
  });

  testWidgets('a section keeps its scroll while another one is shown', (
    tester,
  ) async {
    final index = ValueNotifier(0);
    await tester.pumpWidget(_app(index));
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('home 0'), findsNothing);
    final before = tester.getTopLeft(find.text('home 25')).dy;

    index.value = 1;
    await tester.pumpAndSettle();
    index.value = 0;
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('home 25')).dy, before);
  });
}
