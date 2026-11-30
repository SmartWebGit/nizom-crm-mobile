import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_counts.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';

Map<String, dynamic> _student({
  int studentId = 1,
  String name = 'Шарипов Рустам',
  Object? entryId = 100,
  Object? attendance,
  Object? grade,
  Object? comment,
  Object? category,
}) => {
  'studentId': studentId,
  'studentName': name,
  'entryId': entryId,
  'attendanceStatus': attendance,
  'grade': grade,
  'bonusPoints': null,
  'comment': comment,
  'commentCategory': category,
  'startTime': '14:00:00',
  'endTime': '15:30:00',
};

Map<String, dynamic> _day({List<Object?>? students}) => {
  'lessonId': 10,
  'groupName': 'FL-01',
  'lessonDate': '2026-11-10',
  'dayOfWeek': 2,
  'topic': '  ',
  'homework': 'Глава 3',
  'lessonType': 1,
  'mentorName': 'Али Валиев',
  'status': 1,
  'canEdit': true,
  'canSetHeld': false,
  'students': students ?? [_student(attendance: 0, grade: 95, category: 1)],
};

JournalLesson _lesson(int id, String date) => JournalLesson(
  id: id,
  date: DateTime.parse(date),
  weekday: Weekday.monday,
  type: LessonType.regular,
  status: LessonStatus.scheduled,
  canEdit: true,
  canSetHeld: false,
);

void main() {
  group('JournalDay.fromJson', () {
    test('maps the lesson and its students', () {
      final day = JournalDay.fromJson(_day());
      expect(day.lessonId, 10);
      expect(day.groupName, 'FL-01');
      expect(day.date, DateTime(2026, 11, 10));
      expect(day.weekday, Weekday.tuesday);
      expect(day.type, LessonType.exam);
      expect(day.status, LessonStatus.held);
      expect(day.mentorName, 'Али Валиев');
      expect(day.canEdit, isTrue);
      expect(day.canSetHeld, isFalse);

      final student = day.students.single;
      expect(student.studentName, 'Шарипов Рустам');
      expect(student.entryId, 100);
      expect(student.hasEntry, isTrue);
      expect(student.attendance, AttendanceStatus.present);
      expect(student.grade, 95);
      expect(student.category, CommentCategory.positive);
    });

    test('a blank topic is no topic; the time comes from the cells', () {
      final day = JournalDay.fromJson(_day());
      expect(day.topic, isNull);
      expect(day.homework, 'Глава 3');
      expect(day.startTime, '14:00');
      expect(day.endTime, '15:30');
      expect(day.timeRange, '14:00 — 15:30');
    });

    test('a lesson without students has no time and does not crash', () {
      final day = JournalDay.fromJson(_day(students: const []));
      expect(day.students, isEmpty);
      expect(day.timeRange, isNull);
    });

    test('a student without a cell cannot be edited; "not marked" is null', () {
      final day = JournalDay.fromJson(
        _day(students: [_student(entryId: null)]),
      );
      final student = day.students.single;
      expect(student.hasEntry, isFalse);
      expect(student.attendance, isNull);
    });

    test('missing and unknown values fall back, never throw', () {
      final day = JournalDay.fromJson({'students': 'oops', 'status': 7});
      expect(day.lessonId, 0);
      expect(day.groupName, '');
      expect(day.date, isNull);
      expect(day.type, LessonType.regular);
      expect(day.status, LessonStatus.scheduled);
      expect(day.canEdit, isFalse);
      expect(day.students, isEmpty);
      expect(day.isInFuture, isFalse);
    });

    test('isInFuture compares with today in Dushanbe', () {
      final past = JournalDay.fromJson({..._day(), 'lessonDate': '2000-01-01'});
      final future = JournalDay.fromJson({
        ..._day(),
        'lessonDate': '2999-01-01',
      });
      expect(past.isInFuture, isFalse);
      expect(future.isInFuture, isTrue);
    });
  });

  group('JournalLesson / JournalMonth', () {
    test('JournalLesson.fromJson maps the strip item', () {
      final lesson = JournalLesson.fromJson({
        'id': 7,
        'lessonDate': '2026-11-10T00:00:00',
        'dayOfWeek': 2,
        'lessonType': 2,
        'status': 1,
        'canEdit': true,
        'canSetHeld': true,
      });
      expect(lesson.id, 7);
      expect(lesson.date, DateTime(2026, 11, 10));
      expect(lesson.type, LessonType.test);
      expect(lesson.status, LessonStatus.held);
      expect(lesson.canSetHeld, isTrue);
    });

    test('JournalMonth ignores the Tajik monthName and sorts by date', () {
      final months = [
        JournalMonth.fromJson({
          'year': 2026,
          'month': 2,
          'monthName': 'Феврал',
        }),
        JournalMonth.fromJson({'year': 2025, 'month': 12}),
        JournalMonth.fromJson({'year': 2026, 'month': 1}),
      ]..sort();
      expect(months, const [
        JournalMonth(2025, 12),
        JournalMonth(2026, 1),
        JournalMonth(2026, 2),
      ]);
      expect(const JournalMonth(2026, 1), const JournalMonth(2026, 1));
    });
  });

  group('LessonType', () {
    test('exam is graded out of 100, every other lesson out of 10', () {
      expect(LessonType.exam.maxGrade, 100);
      expect(LessonType.regular.maxGrade, 10);
      expect(LessonType.test.maxGrade, 10);
      expect(LessonType.practice.maxGrade, 10);
    });

    test('unknown or missing value is a regular lesson', () {
      expect(LessonType.fromValue(null), LessonType.regular);
      expect(LessonType.fromValue(42), LessonType.regular);
      expect(LessonType.fromValue(3), LessonType.practice);
    });
  });

  group('default month and lesson', () {
    test('current month wins when it has lessons', () {
      const months = [JournalMonth(2026, 9), JournalMonth(2026, 11)];
      expect(
        pickDefaultMonth(months, const JournalMonth(2026, 11)),
        const JournalMonth(2026, 11),
      );
    });

    test('else the latest month before it', () {
      const months = [JournalMonth(2026, 3), JournalMonth(2026, 9)];
      expect(
        pickDefaultMonth(months, const JournalMonth(2026, 11)),
        const JournalMonth(2026, 9),
      );
    });

    test('else the nearest one after it', () {
      const months = [JournalMonth(2027, 3), JournalMonth(2027, 1)];
      expect(
        pickDefaultMonth(months, const JournalMonth(2026, 11)),
        const JournalMonth(2027, 1),
      );
    });

    test('no months, no default', () {
      expect(pickDefaultMonth(const [], const JournalMonth(2026, 11)), isNull);
    });

    test('the last lesson that has started', () {
      final lessons = [
        _lesson(1, '2000-01-01'),
        _lesson(2, '2000-01-08'),
        _lesson(3, '2999-01-01'),
      ];
      expect(pickDefaultLesson(lessons)?.id, 2);
    });

    test('all lessons ahead: the first one', () {
      final lessons = [_lesson(1, '2998-01-01'), _lesson(2, '2999-01-01')];
      expect(pickDefaultLesson(lessons)?.id, 1);
    });

    test('empty month, no default', () {
      expect(pickDefaultLesson(const []), isNull);
    });
  });

  group('JournalCounts', () {
    test('counts every status; unmarked is not "marked"', () {
      final counts = JournalCounts.of(const [
        AttendanceStatus.present,
        AttendanceStatus.present,
        AttendanceStatus.late,
        AttendanceStatus.absent,
        AttendanceStatus.excused,
        null,
      ]);
      expect(counts.present, 2);
      expect(counts.late, 1);
      expect(counts.absent, 1);
      expect(counts.excused, 1);
      expect(counts.unmarked, 1);
      expect(counts.total, 6);
      expect(counts.marked, 5);
    });

    test('no students, all zeros', () {
      final counts = JournalCounts.of(const []);
      expect(counts.total, 0);
      expect(counts.marked, 0);
    });
  });

  group('JournalDraft', () {
    final day = JournalDay.fromJson(
      _day(
        students: [
          _student(attendance: 0, grade: 8),
          _student(studentId: 2, entryId: 101),
          _student(studentId: 3, entryId: null),
        ],
      ),
    );
    final first = day.students[0];
    final second = day.students[1];
    final third = day.students[2];

    test('a new draft has nothing to save', () {
      const draft = JournalDraft();
      expect(draft.isDirty, isFalse);
      expect(draft.toUpdate().isEmpty, isTrue);
    });

    test('the screen shows the unsaved value, else the saved one', () {
      final draft = const JournalDraft().withEntry(
        100,
        const JournalEntryEdit(attendance: AttendanceStatus.late, grade: 9),
      );
      expect(draft.attendanceOf(first), AttendanceStatus.late);
      expect(draft.gradeOf(first), 9);
      expect(draft.attendanceOf(second), isNull);
      expect(draft.attendanceOf(third), isNull);
    });

    test('two edits of one cell merge, the later field wins', () {
      final draft = const JournalDraft()
          .withEntry(100, const JournalEntryEdit(grade: 5))
          .withEntry(
            100,
            const JournalEntryEdit(
              grade: 7,
              comment: 'Молодец',
              category: CommentCategory.positive,
            ),
          )
          .withEntry(
            100,
            const JournalEntryEdit(attendance: AttendanceStatus.absent),
          );
      final edit = draft.entries[100]!;
      expect(edit.grade, 7);
      expect(edit.comment, 'Молодец');
      expect(edit.attendance, AttendanceStatus.absent);
      expect(draft.commentOf(first), 'Молодец');
      expect(draft.categoryOf(first), CommentCategory.positive);
    });

    test('toUpdate carries only what changed', () {
      final draft = const JournalDraft(topic: 'Виджеты')
          .withEntry(100, const JournalEntryEdit(grade: 9))
          .withEntry(
            101,
            const JournalEntryEdit(attendance: AttendanceStatus.present),
          );
      expect(draft.isDirty, isTrue);
      expect(draft.toUpdate().toJson(), {
        'topic': 'Виджеты',
        'entries': [
          {'entryId': 100, 'grade': 9.0},
          {'entryId': 101, 'attendanceStatus': 0},
        ],
      });
    });

    test('gradedCount counts saved and unsaved grades', () {
      expect(const JournalDraft().gradedCount(day.students), 1);
      final draft = const JournalDraft()
          .withEntry(100, const JournalEntryEdit(grade: 0))
          .withEntry(101, const JournalEntryEdit(grade: 6));
      expect(draft.gradedCount(day.students), 1);
      expect(
        const JournalDraft()
            .withEntry(101, const JournalEntryEdit(grade: 6))
            .gradedCount(day.students),
        2,
      );
    });

    test('saving is not a change', () {
      expect(const JournalDraft(saving: true).isDirty, isFalse);
    });
  });

  group('request body', () {
    test('null fields are left out ("do not change")', () {
      expect(const JournalLessonUpdate().toJson(), isEmpty);
      expect(const JournalLessonUpdate().isEmpty, isTrue);
    });

    test('an empty topic is sent: it clears the topic', () {
      const update = JournalLessonUpdate(topic: '');
      expect(update.isEmpty, isFalse);
      expect(update.toJson(), {'topic': ''});
    });

    test('an empty comment is not sent (the API would not erase anything)', () {
      const entry = JournalEntryUpdate(
        entryId: 5,
        comment: '',
        bonusPoints: 12,
        category: CommentCategory.warning,
        attendance: AttendanceStatus.excused,
      );
      expect(entry.toJson(), {
        'entryId': 5,
        'bonusPoints': 12.0,
        'attendanceStatus': 3,
        'commentCategory': 2,
      });
    });
  });

  test(
    'JournalDraft.changeCount: a changed cell once, each lesson field once',
    () {
      expect(const JournalDraft().changeCount, 0);
      final draft = const JournalDraft(topic: 'Циклы', homework: '')
          .withEntry(
            100,
            const JournalEntryEdit(attendance: AttendanceStatus.late),
          )
          .withEntry(100, const JournalEntryEdit(grade: 8))
          .withEntry(101, const JournalEntryEdit(comment: 'Молодец'))
          .withEntry(102, const JournalEntryEdit());
      expect(draft.changeCount, 4);
    },
  );
}
