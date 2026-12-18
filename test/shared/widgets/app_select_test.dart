import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';

import '../../support/test_app.dart';

const _options = [
  AppSelectOption<int>(value: 1, label: 'Active'),
  AppSelectOption<int>(value: 2, label: 'Closed'),
];

void main() {
  group('AppSelect', () {
    testWidgets('reports the option tapped in the sheet', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        testApp(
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
        testApp(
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
        testApp(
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
        testApp(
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
        testApp(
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
        testApp(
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

    testWidgets('a long list can be searched; nothing found says so', (
      tester,
    ) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        testApp(
          AppSelect<int>(
            label: 'Course',
            clearLabel: 'All',
            options: [
              for (var i = 1; i <= 9; i++)
                AppSelectOption<int>(value: i, label: 'Course $i'),
              const AppSelectOption<int>(value: 42, label: 'Математика'),
            ],
            value: null,
            onChanged: calls.add,
          ),
        ),
      );

      await tester.tap(find.byType(AppSelect<int>));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'матем');
      await tester.pumpAndSettle();

      expect(find.text('Course 1'), findsNothing);
      expect(find.text('All'), findsNothing);
      await tester.tap(find.text('Математика'));
      await tester.pumpAndSettle();
      expect(calls, [42]);

      await tester.tap(find.byType(AppSelect<int>));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Ничего не найдено'), findsOneWidget);
    });

    testWidgets('a short list has no search', (tester) async {
      await tester.pumpWidget(
        testApp(
          AppSelect<int>(
            label: 'Status',
            options: _options,
            value: null,
            onChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(AppSelect<int>));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('AppPickerField', () {
    testWidgets(
      'looks focused while its picker is open; a second tap opens nothing',
      (tester) async {
        var opened = 0;
        final sheet = Completer<void>();
        await tester.pumpWidget(
          testApp(
            AppPickerField(
              label: 'Date',
              icon: LucideIcons.calendar,
              onTap: () {
                opened++;
                return sheet.future;
              },
            ),
          ),
        );
        bool focused() => tester
            .widget<InputDecorator>(find.byType(InputDecorator))
            .isFocused;

        expect(focused(), isFalse);
        await tester.tap(find.byType(InputDecorator));
        await tester.pump();
        expect(focused(), isTrue);
        await tester.tap(find.byType(InputDecorator));
        await tester.pump();
        expect(opened, 1);

        sheet.complete();
        await tester.pumpAndSettle();
        expect(focused(), isFalse);
      },
    );

    testWidgets(
      'tells screen readers it is expanded while its picker is open',
      (tester) async {
        final sheet = Completer<void>();
        await tester.pumpWidget(
          testApp(
            AppPickerField(
              label: 'Date',
              icon: LucideIcons.calendar,
              onTap: () => sheet.future,
            ),
          ),
        );
        Finder expanded(bool value) => find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.expanded == value,
        );

        expect(expanded(false), findsOneWidget);
        await tester.tap(find.byType(InputDecorator));
        await tester.pump();
        expect(expanded(true), findsOneWidget);

        sheet.complete();
        await tester.pumpAndSettle();
        expect(expanded(false), findsOneWidget);
      },
    );
  });
}
