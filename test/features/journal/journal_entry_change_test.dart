import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_entry_change.dart';

const _saved = JournalEntryValues(
  attendance: AttendanceStatus.present,
  grade: 8,
  bonusPoints: 2,
  comment: 'Молодец',
  category: CommentCategory.positive,
);

JournalEntryResult _diff(
  JournalEntryValues edited, {
  JournalEntryValues saved = _saved,
  bool canClear = true,
  bool editAttendance = true,
}) => JournalEntryResult.between(
  saved: saved,
  edited: edited,
  canClear: canClear,
  editAttendance: editAttendance,
);

void main() {
  test('nothing changed: an empty result', () {
    expect(_diff(_saved).isEmpty, isTrue);
  });

  test('only the changed fields are carried', () {
    final result = _diff(
      const JournalEntryValues(
        attendance: AttendanceStatus.late,
        grade: 9,
        bonusPoints: 2,
        comment: 'Молодец',
        category: CommentCategory.positive,
      ),
    );
    expect(result.attendance, AttendanceStatus.late);
    expect(result.grade, 9);
    expect(result.bonusPoints, isNull);
    expect(result.comment, isNull);
    expect(result.category, isNull);
  });

  test('a removed grade is sent as 0 only when the sheet saves itself', () {
    const edited = JournalEntryValues(
      attendance: AttendanceStatus.present,
      bonusPoints: 2,
      comment: 'Молодец',
      category: CommentCategory.positive,
    );
    expect(_diff(edited).grade, 0);
    expect(_diff(edited, canClear: false).grade, isNull);
  });

  test('marking absent zeroes the old grade and bonus', () {
    final result = _diff(
      const JournalEntryValues(
        attendance: AttendanceStatus.absent,
        comment: 'Молодец',
        category: CommentCategory.positive,
      ),
    );
    expect(result.attendance, AttendanceStatus.absent);
    expect(result.grade, 0);
    expect(result.bonusPoints, 0);
  });

  test('absent without attendance editing: grade and bonus untouched', () {
    const absent = JournalEntryValues(attendance: AttendanceStatus.absent);
    final result = _diff(
      absent,
      saved: const JournalEntryValues(
        attendance: AttendanceStatus.absent,
        grade: 5,
      ),
      editAttendance: false,
    );
    expect(result.grade, isNull);
    expect(result.bonusPoints, isNull);
  });

  test('a not marked student gets no grade even if one was typed', () {
    final result = _diff(
      const JournalEntryValues(grade: 7),
      saved: const JournalEntryValues(),
    );
    expect(result.grade, isNull);
    expect(result.isEmpty, isTrue);
  });

  test('the comment is trimmed; blank or the same is not sent', () {
    expect(
      _diff(
        const JournalEntryValues(
          attendance: AttendanceStatus.present,
          grade: 8,
          bonusPoints: 2,
          comment: '  Отлично  ',
          category: CommentCategory.positive,
        ),
      ).comment,
      'Отлично',
    );
    expect(
      _diff(
        const JournalEntryValues(
          attendance: AttendanceStatus.present,
          grade: 8,
          bonusPoints: 2,
          comment: ' Молодец ',
          category: CommentCategory.positive,
        ),
      ).comment,
      isNull,
    );
    expect(
      _diff(
        const JournalEntryValues(
          attendance: AttendanceStatus.present,
          grade: 8,
          bonusPoints: 2,
          comment: '   ',
          category: CommentCategory.positive,
        ),
      ).comment,
      isNull,
    );
  });

  test('allowsGrade: only a marked student who is not absent', () {
    expect(null.allowsGrade, isFalse);
    expect(AttendanceStatus.absent.allowsGrade, isFalse);
    expect(AttendanceStatus.present.allowsGrade, isTrue);
    expect(AttendanceStatus.late.allowsGrade, isTrue);
    expect(AttendanceStatus.excused.allowsGrade, isTrue);
  });
}
