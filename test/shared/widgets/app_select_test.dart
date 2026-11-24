import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

const _options = [
  AppSelectOption<int>(value: 1, label: 'Active'),
  AppSelectOption<int>(value: 2, label: 'Closed'),
];

void main() {
  group('AppSelect', () {
    testWidgets('reports the option tapped in the sheet', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            options: _options,
            value: null,
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.byType(AppSelect<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();

      expect(calls, [2]);
    });

    testWidgets('shows the label of the current value', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            options: _options,
            value: 1,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('clear row resets the value to null', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            options: _options,
            value: 2,
            clearLabel: 'All',
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();

      expect(calls, [null]);
    });

    testWidgets('labelAbove prints the label over the field, hint inside', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            hint: 'Pick one',
            labelAbove: true,
            options: _options,
            value: null,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Pick one'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Status')).dy,
        lessThan(tester.getTopLeft(find.text('Pick one')).dy),
      );
    });

    testWidgets('labelAbove still opens the sheet and reports the pick', (
      tester,
    ) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            labelAbove: true,
            options: _options,
            value: 1,
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.text('Active'));
      await tester.pumpAndSettle();
      // The sheet is titled with the same label.
      expect(find.text('Status'), findsNWidgets(2));

      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();

      expect(calls, [2]);
    });

    testWidgets('does not open when disabled', (tester) async {
      await tester.pumpWidget(
        _wrap(
          AppSelect<int>(
            label: 'Status',
            options: _options,
            value: null,
            enabled: false,
            onChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(AppSelect<int>));
      await tester.pumpAndSettle();

      expect(find.text('Active'), findsNothing);
    });
  });
}
