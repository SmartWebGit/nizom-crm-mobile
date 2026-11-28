import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

/// One student's month in the group, counted from the journal's month table: attendance, the
/// average grade and the absences, for the tabs of the group screen.
class GroupStudentMonth {
  const GroupStudentMonth({
    this.attendancePercent,
    this.averageGrade,
    this.absences = 0,
    this.absentStreak = 0,
  });

  /// From this many absences in a row the student's row warns (as on the web dashboard).
  static const int alertStreak = 3;

  /// Present or late out of the marked lessons where the student was expected (an excused absence
  /// is not counted either way). `null`: nothing marked yet this month.
  final int? attendancePercent;

  /// Average of the grades put this month; `null` without grades.
  final double? averageGrade;

  /// Lessons missed without an excuse this month.
  final int absences;

  /// Absences in a row up to the latest marked lesson. An excused or unmarked lesson neither adds
  /// to the run nor breaks it.
  final int absentStreak;

  bool get isAbsentTooLong => absentStreak >= alertStreak;

  /// By `studentId`. A student without cells gets nothing (the table shows a dash).
  static Map<int, GroupStudentMonth> of(JournalMonthGrid grid) {
    final inOrder = [
      for (final lesson in grid.lessons)
        if (lesson.date != null) lesson,
    ]..sort((a, b) => a.date!.compareTo(b.date!));

    final result = <int, GroupStudentMonth>{};
    for (final student in grid.students) {
      var absent = 0;
      var gradeSum = 0.0;
      var gradeCount = 0;
      for (final cell in student.cells.values) {
        if (cell.attendance == AttendanceStatus.absent) absent++;
        final grade = cell.grade;
        if (grade != null) {
          gradeSum += grade;
          gradeCount++;
        }
      }

      var streak = 0;
      for (final lesson in inOrder.reversed) {
        final attendance = student.cells[lesson.id]?.attendance;
        if (attendance == AttendanceStatus.absent) {
          streak++;
        } else if (attendance == AttendanceStatus.present ||
            attendance == AttendanceStatus.late) {
          break;
        }
      }

      result[student.studentId] = GroupStudentMonth(
        attendancePercent: student.attendancePercent,
        averageGrade: gradeCount == 0 ? null : gradeSum / gradeCount,
        absences: absent,
        absentStreak: streak,
      );
    }
    return result;
  }
}
