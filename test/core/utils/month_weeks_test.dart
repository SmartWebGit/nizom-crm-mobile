import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/utils/month_weeks.dart';

void main() {
  test('a month that starts on Thursday leaves three empty cells', () {
    // 1 October 2026 is a Thursday.
    final weeks = monthWeeks(DateTime(2026, 10), firstDayOfWeek: 1);
    expect(weeks, hasLength(5));
    expect(weeks.first, [
      null,
      null,
      null,
      DateTime(2026, 10),
      DateTime(2026, 10, 2),
      DateTime(2026, 10, 3),
      DateTime(2026, 10, 4),
    ]);
    expect(weeks.last.first, DateTime(2026, 10, 26));
    expect(weeks.last.last, isNull);
  });

  test('a week may start on Sunday', () {
    final weeks = monthWeeks(DateTime(2026, 11), firstDayOfWeek: 0);
    // 1 November 2026 is a Sunday.
    expect(weeks.first.first, DateTime(2026, 11));
    expect(weeks.expand((week) => week).nonNulls, hasLength(30));
  });

  test('spare weeks keep the height of a calendar', () {
    final weeks = monthWeeks(
      DateTime(2027, 2, 14),
      firstDayOfWeek: 1,
      minWeeks: 6,
    );
    // February 2027 fills four weeks exactly: Monday the 1st to Sunday the 28th.
    expect(weeks, hasLength(6));
    expect(weeks[3].last, DateTime(2027, 2, 28));
    expect(weeks[4], everyElement(isNull));
    for (final week in weeks) {
      expect(week, hasLength(7));
    }
  });
}
