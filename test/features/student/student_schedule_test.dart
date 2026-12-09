import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_schedule.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';

StudentUpcomingLesson _lesson(String date, String? start, String? end) =>
    StudentUpcomingLesson.fromJson({
      'date': date,
      'startTime': start,
      'endTime': end,
      'groupId': 1,
      'groupName': 'Group',
    });

void main() {
  test('lessons go under their day in order; the one going on is live', () {
    final now = DateTime(2026, 12, 9, 11, 30);
    final days = studentScheduleDays([
      _lesson('2026-12-09', '11:00:00', '13:00:00'),
      _lesson('2026-12-09', '14:00:00', '15:00:00'),
      _lesson('2026-12-11', '11:00:00', '13:00:00'),
      _lesson('2026-12-10', null, null),
    ], now);

    expect(days.map((day) => day.date), [
      DateTime(2026, 12, 9),
      DateTime(2026, 12, 10),
      DateTime(2026, 12, 11),
    ]);
    expect(days.first.lessons.map((entry) => entry.live), [true, false]);
    // Same time on another day is not live.
    expect(days.last.lessons.single.live, isFalse);
    expect(days[1].lessons.single.live, isFalse);
  });

  test('a lesson without a date is left out', () {
    final lesson = StudentUpcomingLesson.fromJson({
      'groupId': 1,
      'groupName': 'Group',
    });
    expect(studentScheduleDays([lesson], DateTime(2026, 12, 9)), isEmpty);
  });
}
