import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_day_cell.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_days_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_weekday_label.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';

import '../../support/record_sounds.dart';
import '../../support/test_app.dart';

void main() {
  bool selectedOn(WidgetTester tester, int day) => tester
      .widget<AppCalendarDayCell>(
        find.ancestor(
          of: find.text('$day'),
          matching: find.byType(AppCalendarDayCell),
        ),
      )
      .selected;

  AppCalendarKey keyOf(WidgetTester tester, String text) =>
      tester.widget<AppCalendarKey>(
        find.ancestor(
          of: find.text(text),
          matching: find.byType(AppCalendarKey),
        ),
      );

  Future<void> pumpCalendar(
    WidgetTester tester, {
    required ValueChanged<DateTime> onPicked,
    DateTime? initial,
    DateTime? first,
    DateTime? last,
    bool pickMonth = false,
    bool Function(DateTime month)? isMonthEnabled,
  }) => pumpApp(
    tester,
    SingleChildScrollView(
      child: AppMonthCalendar(
        initial: initial ?? DateTime(2026, 11),
        first: first ?? DateTime(2020),
        last: last ?? DateTime(2026, 12, 31),
        pickMonth: pickMonth,
        isMonthEnabled: isMonthEnabled,
        onPicked: onPicked,
      ),
    ),
  );

  testWidgets('the weekdays are named in the language of the app', (
    tester,
  ) async {
    Future<List<String>> names(Locale locale) async {
      await pumpApp(
        tester,
        SingleChildScrollView(
          child: AppMonthCalendar(
            initial: DateTime(2026, 11),
            first: DateTime(2020),
            last: DateTime(2026, 12, 31),
            onPicked: (_) {},
          ),
        ),
        locale: locale,
      );
      return [
        for (final label in tester.widgetList<AppCalendarWeekdayLabel>(
          find.byType(AppCalendarWeekdayLabel),
        ))
          label.text,
      ];
    }

    expect(await names(AppLocales.ru), [
      'Пн',
      'Вт',
      'Ср',
      'Чт',
      'Пт',
      'Сб',
      'Вс',
    ]);
    expect(await names(AppLocales.tg), [
      'Дш',
      'Сш',
      'Чш',
      'Пш',
      'Ҷм',
      'Шн',
      'Як',
    ]);
  });

  testWidgets('with isSelected several days are filled in', (tester) async {
    final picked = {DateTime(2026, 11, 3), DateTime(2026, 11, 5)};
    DateTime? tapped;
    await tester.pumpWidget(
      testApp(
        SingleChildScrollView(
          child: AppMonthCalendar(
            initial: DateTime(2026, 11),
            first: DateTime(2026, 11),
            last: DateTime(2026, 11, 30),
            isSelected: picked.contains,
            onPicked: (day) => tapped = day,
          ),
        ),
      ),
    );

    expect(selectedOn(tester, 3), isTrue);
    expect(selectedOn(tester, 5), isTrue);
    expect(selectedOn(tester, 4), isFalse);

    await tester.tap(find.text('10'));
    expect(tapped, DateTime(2026, 11, 10));
  });

  testWidgets('a year, a month and a day are three taps away', (tester) async {
    DateTime? picked;
    await pumpCalendar(tester, onPicked: (day) => picked = day);

    // The month opens the months of the year, the year opens the years.
    await tester.tap(find.text('Ноябрь 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Январь'), findsOneWidget);
    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    expect(find.text('Выберите год'), findsOneWidget);

    await tester.tap(find.text('2023'));
    await tester.pumpAndSettle();
    expect(find.text('2023'), findsOneWidget);
    await tester.tap(find.text('Май'));
    await tester.pumpAndSettle();
    expect(find.text('Май 2023'), findsOneWidget);
    await tester.tap(find.text('10'));

    expect(picked, DateTime(2023, 5, 10));
  });

  testWidgets('months and years outside the range cannot be picked', (
    tester,
  ) async {
    await pumpCalendar(
      tester,
      initial: DateTime(2020, 5),
      first: DateTime(2020, 3, 15),
      onPicked: (_) {},
    );

    await tester.tap(find.text('Май 2020'));
    await tester.pumpAndSettle();
    expect(keyOf(tester, 'Февраль').enabled, isFalse);
    expect(keyOf(tester, 'Март').enabled, isTrue);
    await tester.tap(find.text('2020'));
    await tester.pumpAndSettle();
    expect(find.text('2019'), findsNothing);
    expect(keyOf(tester, '2026').enabled, isTrue);
  });

  testWidgets('a swipe turns the month; at the end of the range it stays', (
    tester,
  ) async {
    await pumpCalendar(tester, onPicked: (_) {});
    final grid = find.byType(AppCalendarDaysView);

    await tester.fling(grid, const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Декабрь 2026'), findsOneWidget);

    // December 2026 is the last month.
    await tester.fling(grid, const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Декабрь 2026'), findsOneWidget);

    await tester.fling(grid, const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    await tester.fling(grid, const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Октябрь 2026'), findsOneWidget);
  });

  testWidgets('a month picker returns the month and skips months not allowed', (
    tester,
  ) async {
    DateTime? picked;
    await pumpCalendar(
      tester,
      pickMonth: true,
      isMonthEnabled: (month) => month.month.isEven,
      onPicked: (month) => picked = month,
    );

    expect(find.text('Январь'), findsOneWidget);
    expect(keyOf(tester, 'Январь').enabled, isFalse);
    await tester.tap(find.text('Июнь'));
    expect(picked, DateTime(2026, 6));
  });

  group('sounds', () {
    testWidgets('turning steps, a picked month is a choice', (tester) async {
      final played = recordSounds();
      await pumpCalendar(tester, onPicked: (_) {});

      final previous = MaterialLocalizations.of(
        tester.element(find.byType(AppMonthCalendar)),
      ).previousMonthTooltip;
      await tester.tap(find.byTooltip(previous));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Октябрь 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Март'));
      await tester.pumpAndSettle();

      expect(played, [AppSound.down, AppSound.tap]);
    });
  });
}
