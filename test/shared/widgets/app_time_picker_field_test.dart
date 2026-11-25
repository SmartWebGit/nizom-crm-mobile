import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';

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
  testWidgets('shows the time as HH:mm under its label', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 14, minute: 30),
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Начало'), findsOneWidget);
    expect(find.text('14:30'), findsOneWidget);
  });

  testWidgets('opens hour and minute wheels in a sheet, not the clock dial', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 14, minute: 30),
          onChanged: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('14:30'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('"Done" returns the time on the wheels', (tester) async {
    TimeOfDay? picked;
    await tester.pumpWidget(
      _wrap(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 14, minute: 30),
          onChanged: (time) => picked = time,
        ),
      ),
    );

    await tester.tap(find.text('14:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();

    expect(picked, const TimeOfDay(hour: 14, minute: 30));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('closing the sheet without "Done" keeps the old time', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      _wrap(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 14, minute: 30),
          onChanged: (_) => calls++,
        ),
      ),
    );

    await tester.tap(find.text('14:30'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20)); // the dimmed area above the sheet
    await tester.pumpAndSettle();

    expect(calls, 0);
  });

  testWidgets('an empty time shows the hint, not an empty box', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppTimePickerField(
          label: 'Начало',
          value: null,
          hint: 'Выберите время',
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Выберите время'), findsOneWidget);
  });
}
