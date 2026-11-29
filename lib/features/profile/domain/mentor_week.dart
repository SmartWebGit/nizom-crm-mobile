import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';

/// One lesson of the week; [live] while it goes on.
class MentorWeekLesson {
  const MentorWeekLesson({required this.item, required this.live});

  final MentorScheduleItem item;
  final bool live;
}

/// One day of the week with its lessons in time order.
class MentorWeekDay {
  const MentorWeekDay({
    required this.weekday,
    required this.date,
    required this.lessons,
  });

  final Weekday weekday;
  final DateTime date;
  final List<MentorWeekLesson> lessons;
}

/// The mentor's current week (`weeklySchedule` of the dashboard) seen from today: today first, then
/// the days up to Sunday, and the days that have passed. A day without lessons is left out, except
/// today. The server counts days as .NET does (0 is Sunday).
class MentorWeek {
  const MentorWeek({
    required this.today,
    required this.upcoming,
    required this.past,
  });

  /// [now] is the Dushanbe wall clock.
  factory MentorWeek.from(List<MentorScheduleItem> schedule, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final minute = now.hour * 60 + now.minute;

    MentorWeekDay day(Weekday weekday) {
      final isToday = weekday.number == now.weekday;
      final items = [
        for (final item in schedule)
          if (Weekday.fromNumber(item.dayOfWeek) == weekday) item,
      ]..sort((a, b) => _start(a).compareTo(_start(b)));
      return MentorWeekDay(
        weekday: weekday,
        date: DateTime(
          today.year,
          today.month,
          today.day + weekday.number - now.weekday,
        ),
        lessons: [
          for (final item in items)
            MentorWeekLesson(
              item: item,
              live: isToday && _start(item) <= minute && minute < _end(item),
            ),
        ],
      );
    }

    final days = [for (final weekday in Weekday.values) day(weekday)];
    List<MentorWeekDay> taught(bool Function(int number) where) => [
      for (final day in days)
        if (where(day.weekday.number) && day.lessons.isNotEmpty) day,
    ];

    return MentorWeek(
      today: days.firstWhere((day) => day.weekday.number == now.weekday),
      upcoming: taught((number) => number > now.weekday),
      past: taught((number) => number < now.weekday),
    );
  }

  final MentorWeekDay today;
  final List<MentorWeekDay> upcoming;
  final List<MentorWeekDay> past;

  int get lessonsCount => [
    today,
    ...upcoming,
    ...past,
  ].fold(0, (sum, day) => sum + day.lessons.length);

  static const int _minutesInDay = 24 * 60;

  /// Minutes from midnight; a lesson without a time goes last.
  static int _start(MentorScheduleItem item) {
    final time = parseTime(item.startTime);
    return time == null ? _minutesInDay : time.hour * 60 + time.minute;
  }

  static int _end(MentorScheduleItem item) {
    final time = parseTime(item.endTime);
    return time == null ? 0 : time.hour * 60 + time.minute;
  }
}
