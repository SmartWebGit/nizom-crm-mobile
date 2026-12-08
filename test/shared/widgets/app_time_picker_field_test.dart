import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_picker_field.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_time_wheel_column.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('shows the time as HH:mm under its label', (tester) async {
    await tester.pumpWidget(
      testApp(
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
      testApp(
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
    expect(find.byType(AppTimeWheelColumn), findsNWidgets(2));
    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('"Done" returns the time on the wheels', (tester) async {
    TimeOfDay? picked;
    await tester.pumpWidget(
      testApp(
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

  testWidgets('turning the hours wheel changes the picked hour', (
    tester,
  ) async {
    TimeOfDay? picked;
    await tester.pumpWidget(
      testApp(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 14, minute: 30),
          onChanged: (time) => picked = time,
        ),
      ),
    );

    await tester.tap(find.text('14:30'));
    await tester.pumpAndSettle();
    // One row up on the hours wheel: 14 -> 15.
    await tester.drag(
      find.byType(AppTimeWheelColumn).first,
      const Offset(0, -AppSizes.field),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();

    expect(picked, const TimeOfDay(hour: 15, minute: 30));
  });

  testWidgets('the wheels go round: 00 -> 23 hours, 00 -> 59 minutes', (
    tester,
  ) async {
    TimeOfDay? picked;
    await tester.pumpWidget(
      testApp(
        AppTimePickerField(
          label: 'Начало',
          value: const TimeOfDay(hour: 0, minute: 0),
          onChanged: (time) => picked = time,
        ),
      ),
    );

    await tester.tap(find.text('00:00'));
    await tester.pumpAndSettle();
    // One row down on each wheel: back past zero.
    for (final wheel in find.byType(AppTimeWheelColumn).evaluate().toList()) {
      await tester.drag(
        find.byWidget(wheel.widget),
        const Offset(0, AppSizes.field),
      );
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();

    expect(picked, const TimeOfDay(hour: 23, minute: 59));
  });

  testWidgets('closing the sheet without "Done" keeps the old time', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      testApp(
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
      testApp(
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
