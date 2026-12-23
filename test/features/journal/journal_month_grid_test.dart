import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';

import 'support/fake_journal_repository.dart';

void main() {
  group('JournalMonthGrid.fromJson', () {
    final grid = JournalMonthGrid.fromJson(sampleMonthJson());

    test('reads the month, its lessons and its students', () {
      expect(grid.groupName, 'FL-01');
      expect(grid.year, 2000);
      expect(grid.month, 1);
      expect(grid.lessons.map((l) => l.id), [10, 11]);
      expect(grid.lessons.last.type, LessonType.exam);
      expect(grid.students.map((s) => s.name), [
        'Шарипов Рустам',
        'Каримова Мадина',
        'Назаров Фарход',
      ]);
      expect(grid.isEmpty, isFalse);
    });

    test('puts the cells of a student by lesson and keeps the total', () {
      final sharipov = grid.students.first;
      expect(sharipov.totalPoints, 10);
      expect(sharipov.cells.keys, [10, 11]);

      final cell = sharipov.cells[10]!;
      expect(cell.entryId, 100);
      expect(cell.attendance, AttendanceStatus.present);
      expect(cell.grade, 8);
      expect(cell.bonusPoints, 2);
      expect(cell.comment, 'Молодец');
      expect(cell.category, CommentCategory.positive);
      expect(cell.hasComment, isTrue);
    });

    test('a zero grade is "no grade", not a grade of 0', () {
      final cell = grid.students.first.cells[11]!;
      expect(cell.grade, isNull);
      expect(cell.attendance, isNull);
      expect(cell.hasComment, isFalse);
    });

    test('a student without cells has an empty row', () {
      expect(grid.students.last.cells, isEmpty);
    });

    test('reads who changed a cell last', () {
      final audit = grid.students.first.cells[10]!.audit!;
      expect(audit.updatedBy, 'Али Каримов');
      expect(audit.updatedAt, DateTime(2026, 10, 27, 15, 25));
      expect(grid.students.first.cells[11]!.audit, isNull);
    });

    test('a broken payload gives an empty month, not a crash', () {
      final empty = JournalMonthGrid.fromJson({
        'lessons': 5,
        'progresses': null,
      });
      expect(empty.lessons, isEmpty);
      expect(empty.students, isEmpty);
      expect(empty.isEmpty, isTrue);
    });

    test('an unknown attendance or category is "none"', () {
      final cell = JournalCell.fromJson({
        'id': 1,
        'lessonId': 2,
        'attendanceStatus': 99,
        'commentCategory': 99,
        'comment': '   ',
      });
      expect(cell.attendance, isNull);
      expect(cell.category, isNull);
      expect(cell.comment, isNull);
    });

    test('a month with lessons but no students is empty', () {
      final json = sampleMonthJson()..['progresses'] = <Object?>[];
      expect(JournalMonthGrid.fromJson(json).isEmpty, isTrue);
    });
  });

  group('JournalMonthGrid.isLastUnmarked', () {
    // Lesson 10 is marked, in lesson 11 nobody is; the third student has no cells at all.
    final grid = JournalMonthGrid.fromJson(sampleMonthJson());

    test('is not said while others are not marked, or about a marked one', () {
      expect(grid.isLastUnmarked(lessonId: 11, studentId: 1), isFalse);
      expect(grid.isLastUnmarked(lessonId: 10, studentId: 1), isFalse);
    });

    test('is said about the only one left; no cell in the lesson does not '
        'count', () {
      final almost = markedInLesson11(grid, studentId: 2);
      expect(almost.isLastUnmarked(lessonId: 11, studentId: 1), isTrue);
      expect(almost.isLastUnmarked(lessonId: 11, studentId: 2), isFalse);
      expect(almost.isLastUnmarked(lessonId: 11, studentId: 3), isFalse);
    });
  });

  group('JournalEntryUpdate.toBody', () {
    test('carries only what changed; a zero grade is a value', () {
      const update = JournalEntryUpdate(
        entryId: 100,
        grade: 0,
        bonusPoints: 0,
        attendance: AttendanceStatus.absent,
      );
      expect(update.toBody(), {
        'grade': 0.0,
        'bonusPoints': 0.0,
        'attendanceStatus': 1,
      });
      expect(update.isEmpty, isFalse);
    });

    test('an empty comment is not sent (it would not erase the saved one)', () {
      const update = JournalEntryUpdate(entryId: 100, comment: '');
      expect(update.toBody(), isEmpty);
      expect(update.isEmpty, isTrue);
    });

    test('toJson adds the cell id for the batch request', () {
      const update = JournalEntryUpdate(
        entryId: 100,
        comment: 'Хорошо',
        category: CommentCategory.positive,
      );
      expect(update.toJson(), {
        'entryId': 100,
        'comment': 'Хорошо',
        'commentCategory': 1,
      });
    });
  });

  group('journalNavProvider', () {
    ProviderContainer container() {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      // The provider is auto-dispose: a listener keeps its state while the test reads it.
      c.listen(journalNavProvider(1), (_, _) {});
      return c;
    }

    test('starts on the day, with nothing picked', () {
      final state = container().read(journalNavProvider(1));
      expect(state.view, JournalView.day);
      expect(state.period, isNull);
      expect(state.lessonId, isNull);
    });

    test('switching the view keeps the month and the lesson', () {
      final c = container();
      final nav = c.read(journalNavProvider(1).notifier);
      nav
        ..selectPeriod(const JournalMonth(2000, 1))
        ..selectLesson(10)
        ..selectView(JournalView.month);

      final state = c.read(journalNavProvider(1));
      expect(state.view, JournalView.month);
      expect(state.period, const JournalMonth(2000, 1));
      expect(state.lessonId, 10);
    });

    test('a new month drops the lesson pick but keeps the view', () {
      final c = container();
      final nav = c.read(journalNavProvider(1).notifier);
      nav
        ..selectView(JournalView.month)
        ..selectLesson(10)
        ..selectPeriod(const JournalMonth(2000, 2));

      final state = c.read(journalNavProvider(1));
      expect(state.view, JournalView.month);
      expect(state.lessonId, isNull);
    });

    test('a tap on a date of the table opens that lesson as a day', () {
      final c = container();
      final nav = c.read(journalNavProvider(1).notifier);
      nav
        ..selectPeriod(const JournalMonth(2000, 1))
        ..selectView(JournalView.month)
        ..openLesson(11);

      final state = c.read(journalNavProvider(1));
      expect(state.view, JournalView.day);
      expect(state.lessonId, 11);
      expect(state.period, const JournalMonth(2000, 1));
    });
  });

  group('pickDefaultLesson', () {
    test('is not touched by the month grid: still the last started lesson', () {
      final grid = JournalMonthGrid.fromJson(
        sampleMonthJson(secondLessonDate: '2999-01-12'),
      );
      expect(pickDefaultLesson(grid.lessons)!.id, 10);
    });
  });
}
