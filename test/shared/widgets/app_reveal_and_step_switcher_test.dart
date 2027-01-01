import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_step_switcher.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('AppReveal', () {
    testWidgets('takes no room without a child and grows when one appears', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const AppReveal()));
      expect(tester.getSize(find.byType(AppReveal)).height, 0);

      await tester.pumpWidget(
        _wrap(const AppReveal(child: SizedBox(height: 40, child: Text('Hi')))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hi'), findsOneWidget);
      expect(tester.getSize(find.byType(AppReveal)).height, 40);

      await tester.pumpWidget(_wrap(const AppReveal()));
      // Smoothly fades out mid-exit (does not hard-cut on frame 0 even without a child key).
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.text('Hi'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Hi'), findsNothing);
      expect(tester.getSize(find.byType(AppReveal)).height, 0);
    });
  });

  group('AppStepSwitcher', () {
    testWidgets(
      'shows the new step and drops the old one when the key changes',
      (tester) async {
        Widget step(int n) => _wrap(
          AppStepSwitcher(
            child: KeyedSubtree(key: ValueKey(n), child: Text('step $n')),
          ),
        );

        await tester.pumpWidget(step(1));
        expect(find.text('step 1'), findsOneWidget);

        await tester.pumpWidget(step(2));
        // Both are on screen while the switch plays.
        expect(find.text('step 1'), findsOneWidget);
        expect(find.text('step 2'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('step 1'), findsNothing);
        expect(find.text('step 2'), findsOneWidget);
      },
    );

    testWidgets(
      'slides forward from right and backward from left based on stepIndex',
      (tester) async {
        Widget step(int n) => _wrap(
          SizedBox(
            width: 300,
            child: AppStepSwitcher(
              stepIndex: n,
              child: KeyedSubtree(key: ValueKey(n), child: Text('step $n')),
            ),
          ),
        );

        await tester.pumpWidget(step(0));
        final restX = tester.getCenter(find.text('step 0')).dx;

        await tester.pumpWidget(step(1));
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.getCenter(find.text('step 1')).dx, greaterThan(restX));
        await tester.pumpAndSettle();

        await tester.pumpWidget(step(0));
        await tester.pump(const Duration(milliseconds: 30));
        expect(tester.getCenter(find.text('step 0')).dx, lessThan(restX));
        await tester.pumpAndSettle();
      },
    );
  });
}
