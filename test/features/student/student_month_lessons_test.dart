import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/student/domain/student_month_lessons.dart';

import '../journal/support/fake_journal_repository.dart';

JournalMonthGrid _grid({String secondLessonDate = '2000-01-12'}) {
  final json = sampleMonthJson(secondLessonDate: secondLessonDate);
  final lessons = json['lessons'] as List<Object?>;
  (lessons.first! as Map<String, Object?>)
    ..['topic'] = 'Present Perfect'
    ..['homework'] = 'Упр. 3';
  return JournalMonthGrid.fromJson(json);
}

void main() {
  test('the own row of the month, newest first, with topic and marks', () {
    final lessons = studentMonthLessons(_grid(), groupId: 5, studentId: 1);

    expect(lessons.map((lesson) => lesson.date), [
      DateTime(2000, 1, 12),
      DateTime(2000, 1, 10),
    ]);
    final first = lessons.last;
    expect(first.groupId, 5);
    expect(first.topic, 'Present Perfect');
    expect(first.homework, 'Упр. 3');
    expect(first.attendanceStatus, AttendanceStatus.present);
    expect(first.grade, 8);
    expect(first.bonusPoints, 2);
    expect(lessons.first.attendanceStatus, isNull);
  });

  test('a coming lesson is left out', () {
    final lessons = studentMonthLessons(
      _grid(secondLessonDate: '2999-01-12'),
      groupId: 5,
      studentId: 1,
    );

    expect(lessons.map((lesson) => lesson.date), [DateTime(2000, 1, 10)]);
  });

  test('nothing without a grid, a row or the cells', () {
    expect(studentMonthLessons(null, groupId: 5, studentId: 1), isEmpty);
    expect(studentMonthLessons(_grid(), groupId: 5, studentId: 99), isEmpty);
    // Student 3 joined later: a row without cells shows no lessons.
    expect(studentMonthLessons(_grid(), groupId: 5, studentId: 3), isEmpty);
  });
}
