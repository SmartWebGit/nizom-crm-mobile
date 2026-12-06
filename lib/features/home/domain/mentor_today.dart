import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';

/// Where a lesson of today stands right now.
enum TodayPhase {
  /// Ended and marked.
  marked,

  /// Ended, nobody marked yet.
  unmarked,

  /// Going on now.
  now,

  /// Later today.
  upcoming,
}

/// One lesson of today on the mentor's "Today" screen.
class TodayLesson {
  const TodayLesson({
    required this.groupId,
    required this.groupName,
    required this.start,
    required this.end,
    required this.classroom,
    required this.studentCount,
    required this.phase,
    required this.minutesToStart,
    required this.minutesToEnd,
    required this.presentCount,
    required this.markedCount,
  });

  final int groupId;
  final String groupName;
  final TimeOfDay start;
  final TimeOfDay end;
  final String? classroom;
  final int? studentCount;
  final TodayPhase phase;

  /// Minutes until the start (negative once it started).
  final int minutesToStart;

  /// Minutes until the end (negative once it ended).
  final int minutesToEnd;

  /// Present (and late) / all marked, from the day's lesson when the dashboard has it.
  final int? presentCount;
  final int? markedCount;
}

/// A lesson of an earlier day (up to [MentorToday.attentionDays] back) that nobody marked.
class AttentionLesson {
  const AttentionLesson({
    required this.groupId,
    required this.groupName,
    required this.date,
  });

  final int groupId;
  final String groupName;
  final DateTime date;
}

/// What the mentor sees on opening the app (DESIGN.md, "Сегодня"): today's lessons in time order,
/// the one going on (or the next one) for the hero card, and what needs attention. Built from the
/// mentor dashboard (`weeklySchedule`, `groups`, `recentLessons`); [now] is the Dushanbe wall clock.
class MentorToday {
  const MentorToday({
    required this.lessons,
    required this.attention,
    required this.activeGroups,
  });

  final List<TodayLesson> lessons;

  /// Lessons of today that ended unmarked first, then earlier days.
  final List<AttentionLesson> attention;
  final int activeGroups;

  /// How many days back an unmarked lesson still counts as "needs attention".
  static const int attentionDays = 3;

  /// The lesson going on now, else the next one today; `null` when the day is over.
  TodayLesson? get focus {
    for (final lesson in lessons) {
      if (lesson.phase == TodayPhase.now) return lesson;
    }
    for (final lesson in lessons) {
      if (lesson.phase == TodayPhase.upcoming) return lesson;
    }
    return null;
  }

  /// Ended lessons of today with no marks.
  int get unmarkedCount =>
      lessons.where((lesson) => lesson.phase == TodayPhase.unmarked).length;

  factory MentorToday.from(MentorDashboard dashboard, DateTime now) {
    // `weeklySchedule` uses .NET DayOfWeek: 0 Sunday … 6 Saturday. Dart: 1 Monday … 7 Sunday.
    final dotnetDay = now.weekday % 7;
    final today = DateTime(now.year, now.month, now.day);
    final nowMinutes = now.hour * 60 + now.minute;

    final groups = {for (final group in dashboard.groups) group.groupId: group};
    final todaysMarks = <int, MentorDashboardLesson>{};
    final attention = <AttentionLesson>[];
    for (final lesson in dashboard.recentLessons) {
      final date = lesson.lessonDate;
      if (date == null) continue;
      final day = DateTime(date.year, date.month, date.day);
      final marked = lesson.presentCount + lesson.absentCount > 0;
      if (day == today) {
        todaysMarks.putIfAbsent(lesson.groupId, () => lesson);
      } else if (!marked &&
          day.isBefore(today) &&
          today.difference(day).inDays <= attentionDays) {
        attention.add(
          AttentionLesson(
            groupId: lesson.groupId,
            groupName: lesson.groupName,
            date: day,
          ),
        );
      }
    }

    final lessons = <TodayLesson>[];
    for (final item in dashboard.weeklySchedule) {
      if (item.dayOfWeek != dotnetDay) continue;
      final start = parseTime(item.startTime);
      final end = parseTime(item.endTime);
      if (start == null || end == null) continue;
      final startMinutes = start.hour * 60 + start.minute;
      final endMinutes = end.hour * 60 + end.minute;
      final mark = todaysMarks[item.groupId];
      final markedCount = mark == null
          ? null
          : mark.presentCount + mark.absentCount;
      final phase = nowMinutes < startMinutes
          ? TodayPhase.upcoming
          : nowMinutes < endMinutes
          ? TodayPhase.now
          : (markedCount ?? 0) > 0
          ? TodayPhase.marked
          : TodayPhase.unmarked;
      lessons.add(
        TodayLesson(
          groupId: item.groupId,
          groupName: item.groupName,
          start: start,
          end: end,
          classroom: item.classroomName ?? groups[item.groupId]?.classroomName,
          studentCount: groups[item.groupId]?.studentCount,
          phase: phase,
          minutesToStart: startMinutes - nowMinutes,
          minutesToEnd: endMinutes - nowMinutes,
          presentCount: mark?.presentCount,
          markedCount: markedCount,
        ),
      );
    }
    lessons.sort(
      (a, b) => (a.start.hour * 60 + a.start.minute).compareTo(
        b.start.hour * 60 + b.start.minute,
      ),
    );
    attention.sort((a, b) => b.date.compareTo(a.date));

    return MentorToday(
      lessons: lessons,
      attention: attention,
      activeGroups: dashboard.stats.activeGroups,
    );
  }
}
