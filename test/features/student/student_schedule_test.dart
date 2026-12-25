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

  test(
    'minutesToStart, minutesToEnd and isEnded compute from Dushanbe clock',
    () {
      final now = DateTime(2026, 12, 9, 10, 45);
      final upcoming = StudentScheduleLesson(
        lesson: _lesson('2026-12-09', '11:00:00', '12:00:00'),
        live: false,
      );
      expect(upcoming.minutesToStart(now), 15);
      expect(upcoming.minutesToEnd(now), isNull);
      expect(upcoming.isEnded(now), isFalse);

      final live = StudentScheduleLesson(
        lesson: _lesson('2026-12-09', '10:00:00', '11:15:00'),
        live: true,
      );
      expect(live.minutesToStart(now), isNull);
      expect(live.minutesToEnd(now), 30);
      expect(live.isEnded(now), isFalse);

      final ended = StudentScheduleLesson(
        lesson: _lesson('2026-12-09', '09:00:00', '10:45:00'),
        live: false,
      );
      expect(ended.isEnded(now), isTrue);

      final liveAtEnd = StudentScheduleLesson(
        lesson: _lesson('2026-12-09', '09:00:00', '10:45:00'),
        live: true,
      );
      expect(liveAtEnd.minutesToEnd(now), isNull);
    },
  );

  test('studentHomeUpcoming returns null when all lessons ended', () {
    final now = DateTime(2026, 12, 9, 18);
    expect(
      studentHomeUpcoming([
        _lesson('2026-12-09', '09:00:00', '10:00:00'),
        _lesson('2026-12-09', '11:00:00', '12:00:00'),
      ], now),
      isNull,
    );
  });

  test('studentHomeUpcoming drops ended lessons, picks live focus, caps following at 3', () {
    final now = DateTime(2026, 12, 9, 11, 30);
    final picked = studentHomeUpcoming([
      _lesson('2026-12-09', '09:00:00', '10:00:00'),
      _lesson('2026-12-09', '11:00:00', '13:00:00'),
      _lesson('2026-12-09', '14:00:00', '15:00:00'),
      _lesson('2026-12-10', '10:00:00', '11:00:00'),
      _lesson('2026-12-11', '10:00:00', '11:00:00'),
      _lesson('2026-12-12', '10:00:00', '11:00:00'),
    ], now)!;

    expect(picked.focus.live, isTrue);
    expect(picked.focus.lesson.startTime, '11:00:00');
    expect(picked.following, hasLength(3));
    expect(picked.following.map((e) => e.lesson.startTime), [
      '14:00:00',
      '10:00:00',
      '10:00:00',
    ]);
  });
}
