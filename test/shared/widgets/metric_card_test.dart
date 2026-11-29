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
