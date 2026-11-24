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

  testWidgets('opens the clock on tap', (tester) async {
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

    expect(find.byType(TimePickerDialog), findsOneWidget);
  });
}
