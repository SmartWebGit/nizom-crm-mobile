import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';

/// One coming lesson as the student's lists draw it; [live] while it goes on.
class StudentScheduleLesson {
  const StudentScheduleLesson({required this.lesson, required this.live});

  final StudentUpcomingLesson lesson;
  final bool live;

  DateTime? get startDateTime {
    final date = lesson.date;
    final start = parseTime(lesson.startTime);
    if (date == null || start == null) return null;
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    );
  }

  DateTime? get endDateTime {
    final date = lesson.date;
    final end = parseTime(lesson.endTime);
    if (date == null || end == null) return null;
    return DateTime.utc(date.year, date.month, date.day, end.hour, end.minute);
  }

  /// Whether this lesson has already finished at [now] (Dushanbe wall clock).
  bool isEnded(DateTime now) {
    final end = endDateTime;
    final current = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    return end != null && !current.isBefore(end);
  }

  /// Minutes until the lesson starts (truncated to the current minute), or `null` once started.
  int? minutesToStart(DateTime now) {
    final start = startDateTime;
    if (start == null) return null;
    final nowMinute = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    final diff = start.difference(nowMinute).inMinutes;
    return diff > 0 ? diff : null;
  }

  /// Minutes left until a live lesson ends, or `null` when not live or already ended.
  int? minutesToEnd(DateTime now) {
    final end = endDateTime;
    if (!live || end == null) return null;
    final nowMinute = DateTime.utc(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    final diff = end.difference(nowMinute).inMinutes;
    return diff > 0 ? diff : null;
  }
}

/// Picks the hero lesson (going on now, else the next upcoming) and up to [maxFollowing]
/// following lessons for the student's home, dropping lessons of today that already ended.
({StudentScheduleLesson focus, List<StudentScheduleLesson> following})?
studentHomeUpcoming(
  List<StudentUpcomingLesson> lessons,
  DateTime now, {
  int maxFollowing = 3,
}) {
  final entries = [
    for (final day in studentScheduleDays(lessons, now))
      for (final entry in day.lessons)
        if (!entry.isEnded(now)) entry,
  ];
  if (entries.isEmpty) return null;
  final focus = entries.firstWhere(
    (entry) => entry.live,
    orElse: () => entries.first,
  );
  final following = [
    for (final entry in entries)
      if (!identical(entry, focus)) entry,
  ].take(maxFollowing).toList(growable: false);
  return (focus: focus, following: following);
}

/// One calendar day of the student's coming lessons, in time order (the server's order).
class StudentScheduleDay {
  const StudentScheduleDay({required this.date, required this.lessons});

  final DateTime date;
  final List<StudentScheduleLesson> lessons;
}

/// The student's coming lessons by day. [now] is the Dushanbe wall clock: a lesson of today
/// between its start and end is [StudentScheduleLesson.live]. Lessons without a date are left out.
List<StudentScheduleDay> studentScheduleDays(
  List<StudentUpcomingLesson> lessons,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final minute = now.hour * 60 + now.minute;
  final days = <DateTime, List<StudentScheduleLesson>>{};

  for (final lesson in lessons) {
    final date = lesson.date;
    if (date == null) continue;
    final day = DateTime(date.year, date.month, date.day);
    final start = _minutes(lesson.startTime);
    final end = _minutes(lesson.endTime);
    final live =
        day == today &&
        start != null &&
        end != null &&
        start <= minute &&
        minute < end;
    (days[day] ??= []).add(StudentScheduleLesson(lesson: lesson, live: live));
  }

  final ordered = days.keys.toList()..sort();
  return [
    for (final day in ordered)
      StudentScheduleDay(date: day, lessons: days[day]!),
  ];
}

int? _minutes(String? value) {
  final time = parseTime(value);
  return time == null ? null : time.hour * 60 + time.minute;
}
