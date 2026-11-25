import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: AppLocales.ru,
    supportedLocales: AppLocales.supported,
    localizationsDelegates: AppLocales.delegates,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  testWidgets('shows the day as DD.MM.YYYY under its label', (tester) async {
    await tester.pumpWidget(
      _wrap(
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
      _wrap(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          minDate: DateTime(2026, 11, 1),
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
      _wrap(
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
      _wrap(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          minDate: DateTime(2026, 11, 1),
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
}
