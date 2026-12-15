import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_calendar_day_cell.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_month_calendar.dart';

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
}
