import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_month_stats.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_student.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';

/// One cell of the month payload (`progresses[].studentEntries[]`).
Map<String, Object?> _cell(int lessonId, int? status, {num grade = 0}) => {
  'id': lessonId * 10,
  'lessonId': lessonId,
  'attendanceStatus': status,
  'grade': grade,
  'bonusPoints': 0,
};

void main() {
  test('GroupStudent reads a membership of /StudentGroup/group/{id}', () {
    final student = GroupStudent.fromJson({
      'id': 77,
      'groupId': 5,
      'isLeft': false,
      'joinDate': '2026-09-12T00:00:00',
      'student': {
        'id': 3,
        'fullName': 'Шарипов Рустам',
        'imagePath': '',
        'joinedDate': '2026-09-01',
        'phoneNumber': '+992900000000',
      },
    });

    expect(student.studentId, 3);
    expect(student.fullName, 'Шарипов Рустам');
    expect(student.imageUrl, isNull);
    expect(student.joinDate, DateTime(2026, 9, 12));
    expect(student.isLeft, isFalse);
  });

  test(
    'LeftGroupStudent keeps the date and a reason only when there is one',
    () {
      final left = LeftGroupStudent.fromJson({
        'studentId': 4,
        'groupId': 5,
        'fullName': 'Каримова Мадина',
        'leftReason': ' ',
        'leftDate': '2026-10-03',
      });

      expect(left.studentId, 4);
      expect(left.leftDate, DateTime(2026, 10, 3));
      expect(left.leftReason, isNull);
    },
  );

  test(
    'GroupStudentMonth counts attendance without excused and averages grades',
    () {
      final grid = JournalMonthGrid.fromJson({
        'groupName': 'FL-01',
        'year': 2026,
        'month': 11,
        'lessons': const [],
        'progresses': [
          {
            'studentId': 3,
            'studentName': 'Шарипов Рустам',
            'monthlyTotalScores': 17,
            'studentEntries': [
              _cell(1, 0, grade: 8), // present
              _cell(2, 2, grade: 9), // late
              _cell(3, 1), // absent
              _cell(4, 3), // excused: not counted
              _cell(5, null), // not marked: not counted
            ],
          },
          {
            'studentId': 4,
            'studentName': 'Каримова Мадина',
            'monthlyTotalScores': 0,
            'studentEntries': [_cell(1, null)],
          },
        ],
      });

      final stats = GroupStudentMonth.of(grid);

      expect(stats[3]?.attendancePercent, 67);
      expect(stats[3]?.averageGrade, 8.5);
      expect(stats[4]?.attendancePercent, isNull);
      expect(stats[4]?.averageGrade, isNull);
    },
  );
}
