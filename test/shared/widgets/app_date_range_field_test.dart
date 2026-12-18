import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_range_field.dart';

import '../../support/test_app.dart';

void main() {
  late DateTime? from;
  late DateTime? to;
  late bool cleared;

  setUp(() {
    from = DateTime(2025, 3, 2);
    to = DateTime(2025, 3, 4);
    cleared = false;
  });

  Widget field({bool openEnd = false, bool canClear = false}) =>
      StatefulBuilder(
        builder: (context, setState) => AppDateRangeField(
          label: 'Период',
          from: from,
          to: to,
          minDate: DateTime(2025, 3),
          maxDate: DateTime(2025, 3, 31),
          openEnd: openEnd,
          onChanged: (start, end) => setState(() {
            from = start;
            to = end;
          }),
          onCleared: canClear
              ? () => setState(() {
                  cleared = true;
                  from = null;
                  to = null;
                })
              : null,
        ),
      );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(InputDecorator));
    await tester.pumpAndSettle();
  }

  Future<void> tapDay(WidgetTester tester, String day) async {
    await tester.tap(find.text(day));
    await tester.pumpAndSettle();
  }

  testWidgets('shows both ends in one field', (tester) async {
    await tester.pumpWidget(testApp(field()));
    expect(find.text('02.03.2025 — 04.03.2025'), findsOneWidget);
  });

  testWidgets(
    'two taps pick the start and the end, the days between light up',
    (tester) async {
      await tester.pumpWidget(testApp(field()));
      await open(tester);

      await tapDay(tester, '10');
      expect(
        find.text('С 10.03.2025. Выберите последний день'),
        findsOneWidget,
      );
      await tapDay(tester, '17');
      expect(find.text('10.03.2025 — 17.03.2025 · 8 дней'), findsOneWidget);

      final between = tester
          .widgetList<AppCalendarKey>(find.byType(AppCalendarKey))
          .where((key) => key.inRange);
      expect(between.map((key) => key.text), [
        '11',
        '12',
        '13',
        '14',
        '15',
        '16',
      ]);

      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(from, DateTime(2025, 3, 10));
      expect(to, DateTime(2025, 3, 17));
    },
  );

  testWidgets('a day before the start becomes the new start', (tester) async {
    await tester.pumpWidget(testApp(field()));
    await open(tester);

    await tapDay(tester, '20');
    await tapDay(tester, '5');
    await tapDay(tester, '8');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();

    expect(from, DateTime(2025, 3, 5));
    expect(to, DateTime(2025, 3, 8));
  });

  testWidgets('one day alone is a one-day range, or open-ended with openEnd', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(field()));
    await open(tester);
    await tapDay(tester, '12');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect((from, to), (DateTime(2025, 3, 12), DateTime(2025, 3, 12)));

    await tester.pumpWidget(testApp(field(openEnd: true)));
    await open(tester);
    await tapDay(tester, '14');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect((from, to), (DateTime(2025, 3, 14), null));
    expect(find.text('с 14.03.2025'), findsOneWidget);
  });

  testWidgets('"Clear dates" empties the range; closing keeps it', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(field()));
    await open(tester);
    expect(find.text('Убрать даты'), findsNothing);
    await tapDay(tester, '9');
    // Closed without "Done": nothing changes.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect((from, to), (DateTime(2025, 3, 2), DateTime(2025, 3, 4)));

    await tester.pumpWidget(testApp(field(canClear: true)));
    await open(tester);
    await tester.tap(find.text('Убрать даты'));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
    expect((from, to), (null, null));
  });

  testWidgets('with openEnd the start tapped again means no end', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(field(openEnd: true)));
    await open(tester);
    await tapDay(tester, '6');
    await tapDay(tester, '6');
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect((from, to), (DateTime(2025, 3, 6), null));
  });

  testWidgets('an old end outside the allowed days is not offered back', (
    tester,
  ) async {
    from = DateTime(2025, 2, 20);
    to = DateTime(2025, 3, 4);
    await tester.pumpWidget(testApp(field()));
    await open(tester);
    expect(find.text('Выберите первый день'), findsOneWidget);
    final done = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Готово'),
    );
    expect(done.onPressed, isNull);
  });
}
