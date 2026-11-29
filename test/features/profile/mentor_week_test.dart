import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_week.dart';

/// [day] as the server numbers it: 0 is Sunday.
MentorScheduleItem _item(int day, String start, String end, [int group = 1]) =>
    MentorScheduleItem(
      dayOfWeek: day,
      startTime: start,
      endTime: end,
      groupId: group,
      groupName: 'G$group',
    );

void main() {
  // Wednesday.
  final wednesday = DateTime(2026, 11, 25, 14, 30);

  test('today first, then the days up to Sunday, the passed ones apart', () {
    final week = MentorWeek.from([
      _item(0, '10:00:00', '11:00:00'),
      _item(1, '10:00:00', '11:00:00'),
      _item(3, '10:00:00', '11:00:00'),
      _item(5, '10:00:00', '11:00:00'),
    ], wednesday);

    expect(week.today.weekday, Weekday.wednesday);
    expect(week.upcoming.map((day) => day.weekday), [
      Weekday.friday,
      Weekday.sunday,
    ]);
    expect(week.past.map((day) => day.weekday), [Weekday.monday]);
    expect(week.lessonsCount, 4);
  });

  test('the dates of this week, also across a month', () {
    final week = MentorWeek.from([
      _item(0, '10:00', '11:00'),
      _item(1, '10:00', '11:00'),
      _item(2, '10:00', '11:00'),
    ], DateTime(2026, 12, 1, 9));

    expect(week.past.single.date, DateTime(2026, 11, 30));
    expect(week.today.date, DateTime(2026, 12));
    expect(week.upcoming.single.date, DateTime(2026, 12, 6));
  });

  test('on Sunday everything else has passed', () {
    final week = MentorWeek.from([
      _item(0, '10:00', '11:00'),
      _item(6, '10:00', '11:00'),
    ], DateTime(2026, 11, 29, 9));

    expect(week.today.lessons, hasLength(1));
    expect(week.upcoming, isEmpty);
    expect(week.past.single.weekday, Weekday.saturday);
  });

  test('lessons in time order, one without a time goes last', () {
    final week = MentorWeek.from([
      _item(3, '', '', 1),
      _item(3, '16:00:00', '17:00:00', 2),
      _item(3, '09:00:00', '10:00:00', 3),
    ], wednesday);

    expect(week.today.lessons.map((l) => l.item.groupId), [3, 2, 1]);
  });

  test('only the lesson going on today is live', () {
    final week = MentorWeek.from([
      _item(3, '14:00:00', '15:30:00', 1),
      _item(3, '15:30:00', '17:00:00', 2),
      _item(3, '12:00:00', '14:30:00', 3),
      _item(4, '14:00:00', '15:30:00', 4),
    ], wednesday);

    expect(
      [
        for (final day in [week.today, ...week.upcoming])
          for (final lesson in day.lessons)
            if (lesson.live) lesson.item.groupId,
      ],
      [1],
    );
  });

  test('a free day today stays, an empty week has no lessons', () {
    final week = MentorWeek.from(const [], wednesday);
    expect(week.today.lessons, isEmpty);
    expect(week.upcoming, isEmpty);
    expect(week.past, isEmpty);
    expect(week.lessonsCount, 0);
  });
}
