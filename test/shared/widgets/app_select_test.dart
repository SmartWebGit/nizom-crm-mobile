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
