import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('shows the day as DD.MM.YYYY under its label', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Дата урока'), findsOneWidget);
    expect(find.text('03.11.2026'), findsOneWidget);
  });

  testWidgets('opens a calendar sheet; one tap on a day picks it and closes', (
    tester,
  ) async {
    DateTime? picked;
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          minDate: DateTime(2026, 11),
          maxDate: DateTime(2026, 11, 30),
          onChanged: (day) => picked = day,
        ),
      ),
    );

    await tester.tap(find.text('03.11.2026'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AppMonthCalendar), findsOneWidget);

    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();

    expect(picked, DateTime(2026, 11, 17));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('does not open when disabled', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          onChanged: (_) {},
          enabled: false,
        ),
      ),
    );

    await tester.tap(find.text('03.11.2026'));
    await tester.pumpAndSettle();

    expect(find.byType(AppMonthCalendar), findsNothing);
  });

  testWidgets('Sundays are red; the 1st of November 2026 is a Sunday', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          minDate: DateTime(2026, 11),
          maxDate: DateTime(2026, 11, 30),
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('03.11.2026'));
    await tester.pumpAndSettle();

    final sunday = tester.widget<Text>(
      find.descendant(
        of: find.byType(AppMonthCalendar),
        matching: find.text('1'),
      ),
    );
    final monday = tester.widget<Text>(
      find.descendant(
        of: find.byType(AppMonthCalendar),
        matching: find.text('2'),
      ),
    );
    final red = AppTheme.light.extension<AppColors>()!.errorText;
    expect(sunday.style?.color, red);
    expect(monday.style?.color, isNot(red));
  });

  testWidgets('a birthday opens with the years; three taps pick the day', (
    tester,
  ) async {
    final year = dushanbeNow().year - 20;
    DateTime? picked;
    await tester.pumpWidget(
      testApp(
        AppDatePickerField.birthday(
          label: 'Дата рождения',
          value: null,
          onChanged: (day) => picked = day,
        ),
      ),
    );

    await tester.tap(find.byType(InputDecorator));
    await tester.pumpAndSettle();
    expect(find.text('Выберите год'), findsOneWidget);

    await tester.tap(find.text('$year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Март'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('14'));
    await tester.pumpAndSettle();

    expect(picked, DateTime(year, 3, 14));
  });

  testWidgets('a day years back is offered without minDate', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата',
          value: DateTime(2010, 5, 7),
          onChanged: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('07.05.2010'));
    await tester.pumpAndSettle();
    expect(find.text('Май 2010'), findsOneWidget);
  });

  testWidgets('"Clear date" empties an optional date; "Today" picks today', (
    tester,
  ) async {
    var cleared = false;
    DateTime? picked;
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата',
          value: DateTime(2026, 1, 5),
          minDate: DateTime(2026),
          maxDate: DateTime(2030),
          onChanged: (day) => picked = day,
          onCleared: () => cleared = true,
        ),
      ),
    );

    await tester.tap(find.text('05.01.2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Убрать дату'));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
    expect(find.byType(BottomSheet), findsNothing);

    await tester.tap(find.text('05.01.2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сегодня'));
    await tester.pumpAndSettle();
    expect(picked, parseDate(dushanbeToday()));
  });

  testWidgets('without onCleared there is no "Clear date"', (tester) async {
    await tester.pumpWidget(
      testApp(
        AppDatePickerField(
          label: 'Дата',
          value: DateTime(2026, 1, 5),
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('05.01.2026'));
    await tester.pumpAndSettle();
    expect(find.text('Убрать дату'), findsNothing);
  });
}
