import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_card_stats.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

JournalLesson _lesson(int id, String date, LessonStatus status) =>
    JournalLesson(
      id: id,
      date: parseDate(date),
      weekday: null,
      type: LessonType.fromValue(null),
      status: status,
      canEdit: true,
      canSetHeld: true,
    );

/// A student with one cell per mark, on lessons 1, 2, 3…
JournalGridStudent _student(int id, List<AttendanceStatus?> marks) =>
    JournalGridStudent(
      studentId: id,
      name: 'Student $id',
      totalPoints: 0,
      cells: {
        for (var i = 0; i < marks.length; i++)
          i + 1: JournalCell(
            entryId: id * 100 + i,
            lessonId: i + 1,
            attendance: marks[i],
          ),
      },
    );

JournalMonthGrid _grid({
  List<JournalLesson> lessons = const [],
  List<JournalGridStudent> students = const [],
}) => JournalMonthGrid(
  groupName: 'A1',
  year: 2026,
  month: 11,
  lessons: lessons,
  students: students,
);

const _p = AttendanceStatus.present;
const _a = AttendanceStatus.absent;

void main() {
  group('attendancePercent', () {
    test('is the average of the students, rounded', () {
      // 100 %, 50 % and 0 %: 50.
      final stats = GroupCardStats.of(
        _grid(
          students: [
            _student(1, [_p, _p]),
            _student(2, [_p, _a]),
            _student(3, [_a, _a]),
          ],
        ),
      );
      expect(stats.attendancePercent, 50);
    });

    test('a student with nothing marked does not pull it down', () {
      final stats = GroupCardStats.of(
        _grid(
          students: [
            _student(1, [_p, _p, _a]),
            _student(2, [null, AttendanceStatus.excused]),
          ],
        ),
      );
      expect(stats.attendancePercent, 67);
    });

    test('is null while nothing is marked', () {
      expect(GroupCardStats.of(_grid()).attendancePercent, isNull);
      expect(
        GroupCardStats.of(
          _grid(
            students: [
              _student(1, [null]),
            ],
          ),
        ).attendancePercent,
        isNull,
      );
    });
  });

  group('journalMissing', () {
    test('a past lesson not held yet is missing', () {
      final stats = GroupCardStats.of(
        _grid(
          lessons: [
            _lesson(1, '2020-01-10', LessonStatus.held),
            _lesson(2, '2020-01-12', LessonStatus.scheduled),
          ],
        ),
      );
      expect(stats.journalMissing, isTrue);
    });

    test('held lessons, today and future ones are not', () {
      final stats = GroupCardStats.of(
        _grid(
          lessons: [
            _lesson(1, '2020-01-10', LessonStatus.held),
            _lesson(2, dushanbeToday(), LessonStatus.scheduled),
            _lesson(3, '2099-01-10', LessonStatus.scheduled),
          ],
        ),
      );
      expect(stats.journalMissing, isFalse);
    });
  });
}
