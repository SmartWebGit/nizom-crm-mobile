import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/metric_card.dart';

import '../../support/test_app.dart';

void main() {
  group('MetricCard', () {
    testWidgets('shows the label and the value', (tester) async {
      await tester.pumpWidget(
        testApp(const MetricCard(label: 'Students', value: '128')),
      );

      expect(find.text('Students'), findsOneWidget);
      expect(find.text('128'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          MetricCard(label: 'Debt', value: '1 200 TJS', onTap: () => taps++),
        ),
      );

      await tester.tap(find.text('Debt'));

      expect(taps, 1);
    });
  });

  group('MetricCard rolling figure', () {
    testWidgets('keeps one scale while the figure rolls', (tester) async {
      var value = '1 000 000 000 TJS';
      late StateSetter setValue;
      await tester.pumpWidget(
        testApp(
          SizedBox(
            width: 160,
            child: StatefulBuilder(
              builder: (context, setState) {
                setValue = setState;
                return MetricCard(label: 'Income', value: value);
              },
            ),
          ),
        ),
      );

      // The long old sum is shrunk to fit; the short new figure must not inherit that scale while
      // the old one is still leaving, and then jump to full size.
      setValue(() => value = '5');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      double width() {
        final finder = find.text('5');
        return tester.getBottomRight(finder).dx - tester.getTopLeft(finder).dx;
      }

      final during = width();
      await tester.pumpAndSettle();
      expect(during, closeTo(width(), 0.5));
    });
  });

  group('KpiRow', () {
    testWidgets('lays out every tile', (tester) async {
      await tester.pumpWidget(
        testApp(
          const KpiRow(
            children: [
              MetricCard(label: 'Income', value: '10 TJS'),
              MetricCard(label: 'Expenses', value: '4 TJS'),
            ],
          ),
        ),
      );

      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);
    });
  });
}
