import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_date_picker_field.dart';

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

  testWidgets('opens the calendar on tap', (tester) async {
    await tester.pumpWidget(
      _wrap(
        AppDatePickerField(
          label: 'Дата урока',
          value: DateTime(2026, 11, 3),
          onChanged: (_) {},
        ),
      ),
    );

    await tester.tap(find.text('03.11.2026'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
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

    expect(find.byType(DatePickerDialog), findsNothing);
  });
}
