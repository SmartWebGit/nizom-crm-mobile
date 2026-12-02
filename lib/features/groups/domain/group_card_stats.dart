import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_schedule.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

/// What a card of the mentor's group list says about the journal of the current month.
class GroupCardStats {
  const GroupCardStats({this.attendancePercent, this.journalMissing = false});

  factory GroupCardStats.of(JournalMonthGrid grid) {
    var sum = 0;
    var counted = 0;
    for (final student in grid.students) {
      final percent = student.attendancePercent;
      if (percent == null) continue;
      sum += percent;
      counted++;
    }
    return GroupCardStats(
      attendancePercent: counted == 0 ? null : (sum / counted).round(),
      journalMissing: grid.lessons.any(
        (lesson) =>
            lesson.status != LessonStatus.held &&
            isBeforeDushanbeToday(lesson.date),
      ),
    );
  }

  /// The average of the students' attendance this month; `null` while nothing is marked.
  final int? attendancePercent;

  /// A lesson of an earlier day of this month is still not held.
  final bool journalMissing;
}

/// What a group's card shows about the group at a moment: finished, going on right now, behind
/// with the journal, low attendance, and the day of the next lesson.
class GroupCardStatus {
  const GroupCardStatus({
    required this.done,
    required this.live,
    required this.journalMissing,
    this.attendancePercent,
    this.nextDay,
  });

  /// [now] is the Dushanbe wall clock; [stats] is `null` when not asked or not loaded yet.
  factory GroupCardStatus.of(
    Group group, {
    required DateTime now,
    GroupCardStats? stats,
  }) {
    final schedule = GroupSchedule(group, now);
    final done = group.status == GroupStatus.completed;
    return GroupCardStatus(
      done: done,
      live: !done && schedule.isNow,
      journalMissing: !done && (stats?.journalMissing ?? false),
      attendancePercent: stats?.attendancePercent,
      nextDay: schedule.nextDay,
    );
  }

  /// The course is finished: no lessons, no journal to catch up.
  final bool done;

  /// A lesson of the group goes on right now.
  final bool live;

  /// A lesson of an earlier day is still not held (never for a finished course).
  final bool journalMissing;
  final int? attendancePercent;

  /// The day of the next lesson; `null` without lesson days.
  final Weekday? nextDay;

  /// Attendance under this share is shown as a warning.
  static const int lowAttendanceBelow = 85;

  bool get lowAttendance {
    final percent = attendancePercent;
    return percent != null && percent < lowAttendanceBelow;
  }
}
