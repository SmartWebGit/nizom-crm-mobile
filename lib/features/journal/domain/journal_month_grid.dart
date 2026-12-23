import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/student_membership.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_cell_change.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

part 'journal_month_grid.freezed.dart';
part 'journal_month_grid.g.dart';

/// One student's cell of one lesson (`progresses[].studentEntries[]` of
/// `GET /api/Journal/{groupId}/month`).
@Freezed(toJson: false)
abstract class JournalCell with _$JournalCell {
  const factory JournalCell({
    /// The cell's own id: what `PATCH /api/Journal/entry/{id}` needs. Never shown.
    @JsonKey(name: 'id', defaultValue: 0) required int entryId,
    @JsonKey(defaultValue: 0) required int lessonId,

    /// `null`: not marked yet.
    @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)
    AttendanceStatus? attendance,

    /// `null`: no grade. The month payload sends `0` for that, and `0` is not a grade here.
    @JsonKey(fromJson: journalPoints) double? grade,
    @JsonKey(fromJson: journalPoints) double? bonusPoints,
    @JsonKey(fromJson: journalText) String? comment,
    @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)
    CommentCategory? category,

    /// Who marked the cell last, and when.
    @JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit,
  }) = _JournalCell;

  const JournalCell._();

  factory JournalCell.fromJson(Map<String, dynamic> json) =>
      _$JournalCellFromJson(json);

  bool get hasComment => comment != null;

  /// See [lastCellChange].
  AuditStamp? get lastChange => lastCellChange(
    audit,
    attendance: attendance,
    grade: grade,
    bonusPoints: bonusPoints,
    comment: comment,
  );
}

/// A student's row of the month: the cells by lesson and the total of the month.
@Freezed(toJson: false)
abstract class JournalGridStudent with _$JournalGridStudent {
  const factory JournalGridStudent({
    /// Used only as a list key, never shown.
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(name: 'studentName', defaultValue: '') required String name,

    /// Sum of grades and bonus points of the month, as the server counts it.
    @JsonKey(name: 'monthlyTotalScores', defaultValue: 0)
    required double totalPoints,

    /// By lesson id. A lesson the student has no cell in is missing.
    @JsonKey(name: 'studentEntries', fromJson: _cellsByLesson)
    required Map<int, JournalCell> cells,

    /// Whether the student is in the group now (not in the month on screen).
    @JsonKey(fromJson: StudentMembership.fromValue)
    @Default(StudentMembership.studying)
    StudentMembership membership,

    /// When they left, were removed or moved; `null` for a student of the group.
    @JsonKey(fromJson: parseDay) DateTime? leftDate,
  }) = _JournalGridStudent;

  const JournalGridStudent._();

  factory JournalGridStudent.fromJson(Map<String, dynamic> json) =>
      _$JournalGridStudentFromJson(json);

  /// Not in the group any more: only the marks of the month are left.
  bool get isFormer => membership != StudentMembership.studying;

  /// Present or late out of the marked lessons where the student was expected (an excused absence
  /// is not counted either way). `null`: nothing marked yet this month.
  int? get attendancePercent {
    var came = 0;
    var absent = 0;
    for (final cell in cells.values) {
      switch (cell.attendance) {
        case AttendanceStatus.present || AttendanceStatus.late:
          came++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.excused || null:
          break;
      }
    }
    final counted = came + absent;
    return counted == 0 ? null : (came * 100 / counted).round();
  }
}

/// The month as a table (`GET /api/Journal/{groupId}/month`): the lessons are the columns, the
/// students the rows.
@Freezed(toJson: false)
abstract class JournalMonthGrid with _$JournalMonthGrid {
  const factory JournalMonthGrid({
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: 0) required int year,
    @JsonKey(defaultValue: 0) required int month,

    /// In date order, as the API sends them.
    @JsonKey(readValue: objectList, defaultValue: <JournalLesson>[])
    required List<JournalLesson> lessons,
    @JsonKey(
      name: 'progresses',
      readValue: objectList,
      defaultValue: <JournalGridStudent>[],
    )
    required List<JournalGridStudent> students,
  }) = _JournalMonthGrid;

  const JournalMonthGrid._();

  factory JournalMonthGrid.fromJson(Map<String, dynamic> json) =>
      _$JournalMonthGridFromJson(json);

  /// Nothing to draw: no lessons or no students.
  bool get isEmpty => lessons.isEmpty || students.isEmpty;

  /// The class as it is now, in the server's order.
  List<JournalGridStudent> get currentStudents => [
    for (final student in students)
      if (!student.isFormer) student,
  ];

  /// Those who have marks in the month but are not in the group any more.
  List<JournalGridStudent> get formerStudents => [
    for (final student in students)
      if (student.isFormer) student,
  ];

  /// Whether [studentId] is the only one left without a mark in the lesson, so that marking them
  /// finishes it. A student without a cell there does not count, nor does one who has left the
  /// group: nobody waits for their mark.
  bool isLastUnmarked({required int lessonId, required int studentId}) =>
      students.every((student) {
        final isThis = student.studentId == studentId;
        if (student.isFormer && !isThis) return true;
        final cell = student.cells[lessonId];
        if (cell == null || cell.entryId == 0) return !isThis;
        return (cell.attendance == null) == isThis;
      });
}

Map<int, JournalCell> _cellsByLesson(Object? value) => {
  if (value is List)
    for (final cell in value.whereType<Map<String, dynamic>>().map(
      JournalCell.fromJson,
    ))
      cell.lessonId: cell,
};
