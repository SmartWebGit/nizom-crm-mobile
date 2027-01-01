import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/home/domain/mentor_day_lessons.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';

/// Where a lesson of today stands right now.
enum TodayPhase {
  /// Ended and marked as held (by attendance or by hand).
  marked,

  /// Ended, nobody marked it yet.
  unmarked,

  /// Going on now.
  now,

  /// Later today.
  upcoming,
}

/// One lesson of today on the mentor's "Today" screen.
class TodayLesson {
  const TodayLesson({
    this.lessonId,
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
    this.substituteFor,
    this.isUnplanned = false,
    this.isHeld = false,
  });

  final int? lessonId;
  final int groupId;
  final String groupName;
  final TimeOfDay start;
  final TimeOfDay end;
  final String? classroom;

  /// Known for the mentor's own groups only (not for a group he stands in for).
  final int? studentCount;
  final TodayPhase phase;

  /// Minutes until the start (negative once it started).
  final int minutesToStart;

  /// Minutes until the end (negative once it ended).
  final int minutesToEnd;

  /// Present (and late) / all marked, from the day's lesson when the dashboard has it.
  final int? presentCount;
  final int? markedCount;

  /// The teacher by the schedule when the mentor stands in for him today.
  final String? substituteFor;

  /// An extra lesson outside the schedule.
  final bool isUnplanned;

  /// Whether the lesson is already marked as held in the journal.
  final bool isHeld;

  TodayLesson at(int nowMinutes) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final updatedPhase = nowMinutes < startMinutes
        ? TodayPhase.upcoming
        : nowMinutes < endMinutes
        ? TodayPhase.now
        : isHeld
        ? TodayPhase.marked
        : TodayPhase.unmarked;
    return TodayLesson(
      lessonId: lessonId,
      groupId: groupId,
      groupName: groupName,
      start: start,
      end: end,
      classroom: classroom,
      studentCount: studentCount,
      phase: updatedPhase,
      minutesToStart: startMinutes - nowMinutes,
      minutesToEnd: endMinutes - nowMinutes,
      presentCount: presentCount,
      markedCount: markedCount,
      substituteFor: substituteFor,
      isUnplanned: isUnplanned,
      isHeld: isHeld,
    );
  }
}

/// A past lesson of the mentor that nobody marked as held.
class AttentionLesson {
  const AttentionLesson({
    this.lessonId,
    required this.groupId,
    required this.groupName,
    required this.date,
    required this.adminOnly,
  });

  final int? lessonId;
  final int groupId;
  final String groupName;
  final DateTime date;

  /// Older than [MentorToday.markWindowDays]: the mentor cannot mark it any more, an
  /// administrator or a manager does (`nizom-docs/api/journal.md` §13). Counted from the lesson
  /// date only: the backend also allows 7 days from the day a lesson was added to the journal, but
  /// `unmarked-lessons` does not send that day, so a lesson added late may say "admin" too early.
  final bool adminOnly;
}

/// What the mentor sees on opening the app (DESIGN.md, "Сегодня"): today's lessons in time order,
/// the one going on (or the next one) for the hero card, and what needs attention.
///
/// Since 2026-12-07 (`nizom-docs/changes/2026-12-07-role-dashboards.md`) the day's lessons come
/// from `today-lessons` (substitutions included, "held" from the journal) and the past unmarked
/// ones from `unmarked-lessons`; the mentor dashboard adds the counters, rooms and attendance.
/// [now] is the Dushanbe wall clock.
class MentorToday {
  const MentorToday({
    required this.lessons,
    required this.attention,
    required this.attentionTotal,
    required this.activeGroups,
    this.day,
  });

  final List<TodayLesson> lessons;

  /// The newest unmarked lessons of earlier days (the first page).
  final List<AttentionLesson> attention;

  /// All unmarked lessons of earlier days, [attention] and the ones not listed.
  final int attentionTotal;
  final int activeGroups;

  /// The UTC calendar day (Dushanbe date) for which [lessons] were loaded.
  final DateTime? day;

  /// For how many days after a lesson its teacher may still mark it as held.
  static const int markWindowDays = 7;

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

  /// Whether "Needs attention" has rows: today's ended unmarked lessons or earlier listed ones.
  bool get hasAttentionRows =>
      attention.isNotEmpty ||
      lessons.any((lesson) => lesson.phase == TodayPhase.unmarked);

  /// Ended lessons of today that are not marked, and every unmarked lesson of earlier days.
  int get unmarkedCount =>
      lessons.where((lesson) => lesson.phase == TodayPhase.unmarked).length +
      attentionTotal;

  /// Recomputes live lesson phases, countdown minutes, and `adminOnly` flags for [now]
  /// (Dushanbe wall clock) without reloading from the server. When [now] crosses midnight into a
  /// new day, yesterday's lessons stay finished instead of rolling back to `upcoming`.
  MentorToday at(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final pastLoadedDay = day != null && today.isAfter(day!);
    final nowMinutes = pastLoadedDay ? 24 * 60 : now.hour * 60 + now.minute;
    return MentorToday(
      lessons: [for (final lesson in lessons) lesson.at(nowMinutes)],
      attention: [
        for (final item in attention)
          AttentionLesson(
            lessonId: item.lessonId,
            groupId: item.groupId,
            groupName: item.groupName,
            date: item.date,
            adminOnly: today.difference(item.date).inDays > markWindowDays,
          ),
      ],
      attentionTotal: attentionTotal,
      activeGroups: activeGroups,
      day: day,
    );
  }

  factory MentorToday.from({
    required MentorDashboard dashboard,
    required List<DayLesson> dayLessons,
    required UnmarkedLessons unmarked,
    required DateTime now,
  }) {
    // UTC days: a daylight-saving jump of the phone's zone must not shift a day count.
    final today = DateTime.utc(now.year, now.month, now.day);
    final nowMinutes = now.hour * 60 + now.minute;

    final groups = {for (final group in dashboard.groups) group.groupId: group};
    final attendance = {
      for (final lesson in dashboard.recentLessons) lesson.lessonId: lesson,
    };

    final lessons = <TodayLesson>[];
    for (final item in dayLessons) {
      final start = parseTime(item.startTime);
      final end = parseTime(item.endTime);
      if (start == null || end == null) continue;
      final startMinutes = start.hour * 60 + start.minute;
      final endMinutes = end.hour * 60 + end.minute;
      final marks = attendance[item.lessonId];
      final markedCount = marks == null
          ? null
          : marks.presentCount + marks.absentCount;
      final phase = nowMinutes < startMinutes
          ? TodayPhase.upcoming
          : nowMinutes < endMinutes
          ? TodayPhase.now
          : item.isHeld
          ? TodayPhase.marked
          : TodayPhase.unmarked;
      final group = groups[item.groupId];
      lessons.add(
        TodayLesson(
          lessonId: item.lessonId,
          groupId: item.groupId,
          groupName: item.groupName,
          start: start,
          end: end,
          classroom: item.classroomName ?? group?.classroomName,
          studentCount: group?.studentCount,
          phase: phase,
          minutesToStart: startMinutes - nowMinutes,
          minutesToEnd: endMinutes - nowMinutes,
          presentCount: marks?.presentCount,
          markedCount: markedCount,
          substituteFor: item.isSubstitution ? item.scheduledMentorName : null,
          isUnplanned: item.isUnplanned,
          isHeld: item.isHeld,
        ),
      );
    }
    lessons.sort(
      (a, b) => (a.start.hour * 60 + a.start.minute).compareTo(
        b.start.hour * 60 + b.start.minute,
      ),
    );

    final attention = <AttentionLesson>[];
    for (final lesson in unmarked.lessons) {
      final date = lesson.lessonDate;
      if (date == null) continue;
      final day = DateTime.utc(date.year, date.month, date.day);
      attention.add(
        AttentionLesson(
          lessonId: lesson.lessonId,
          groupId: lesson.groupId,
          groupName: lesson.groupName,
          date: day,
          adminOnly: today.difference(day).inDays > markWindowDays,
        ),
      );
    }

    return MentorToday(
      lessons: lessons,
      attention: attention,
      attentionTotal: unmarked.total,
      activeGroups: dashboard.stats.activeGroups,
      day: today,
    );
  }
}
