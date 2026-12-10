import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_recent_lesson.dart';

/// The student's own lessons of one month of a group's journal, newest first, as rows of "My
/// lessons": each lesson's topic and homework with the student's mark and grade. Lessons on a
/// coming day are left out, and so are lessons the student has no cell in (before they joined).
/// Empty without a grid or without the student's row in it.
List<StudentRecentLesson> studentMonthLessons(
  JournalMonthGrid? grid, {
  required int groupId,
  required int studentId,
}) {
  if (grid == null) return const [];
  final row = grid.students
      .where((student) => student.studentId == studentId)
      .firstOrNull;
  if (row == null) return const [];
  return [
    for (final lesson in grid.lessons.reversed)
      if (!lesson.isInFuture && row.cells[lesson.id] != null)
        StudentRecentLesson(
          date: lesson.date,
          groupId: groupId,
          groupName: grid.groupName,
          topic: lesson.topic,
          homework: lesson.homework,
          attendanceStatus: row.cells[lesson.id]!.attendance,
          grade: row.cells[lesson.id]!.grade,
          bonusPoints: row.cells[lesson.id]!.bonusPoints,
        ),
  ];
}
