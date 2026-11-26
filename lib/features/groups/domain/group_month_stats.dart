import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

/// One student's month in the group, counted from the journal's month table: attendance and the
/// average grade, for the "Students" table of the group screen.
class GroupStudentMonth {
  const GroupStudentMonth({this.attendancePercent, this.averageGrade});

  /// Present or late out of the marked lessons where the student was expected (an excused absence
  /// is not counted either way). `null`: nothing marked yet this month.
  final int? attendancePercent;

  /// Average of the grades put this month; `null` without grades.
  final double? averageGrade;

  /// By `studentId`. A student without cells gets nothing (the table shows a dash).
  static Map<int, GroupStudentMonth> of(JournalMonthGrid grid) {
    final result = <int, GroupStudentMonth>{};
    for (final student in grid.students) {
      var came = 0;
      var counted = 0;
      var gradeSum = 0.0;
      var gradeCount = 0;
      for (final cell in student.cells.values) {
        switch (cell.attendance) {
          case AttendanceStatus.present || AttendanceStatus.late:
            came++;
            counted++;
          case AttendanceStatus.absent:
            counted++;
          case AttendanceStatus.excused || null:
            break;
        }
        final grade = cell.grade;
        if (grade != null) {
          gradeSum += grade;
          gradeCount++;
        }
      }
      result[student.studentId] = GroupStudentMonth(
        attendancePercent: counted == 0 ? null : (came * 100 / counted).round(),
        averageGrade: gradeCount == 0 ? null : gradeSum / gradeCount,
      );
    }
    return result;
  }
}
