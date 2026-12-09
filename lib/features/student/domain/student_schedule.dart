import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_upcoming_lesson.dart';

/// One coming lesson as the student's lists draw it; [live] while it goes on.
class StudentScheduleLesson {
  const StudentScheduleLesson({required this.lesson, required this.live});

  final StudentUpcomingLesson lesson;
  final bool live;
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
