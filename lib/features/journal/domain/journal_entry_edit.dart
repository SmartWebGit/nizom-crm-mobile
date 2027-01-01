import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';

/// What the mentor changed in one student's cell and has not saved yet. A `null` field is
/// "untouched": it keeps the value from the server.
class JournalEntryEdit {
  const JournalEntryEdit({
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  bool get isEmpty =>
      attendance == null &&
      grade == null &&
      bonusPoints == null &&
      comment == null &&
      category == null;

  /// This edit with [grade] in place of its own; `null`: the grade is untouched.
  JournalEntryEdit withGrade(double? grade) => JournalEntryEdit(
    attendance: attendance,
    grade: grade,
    bonusPoints: bonusPoints,
    comment: comment,
    category: category,
  );

  /// This edit with [comment] cleared (and [category] dropped when [dropCategory] is true).
  JournalEntryEdit withoutComment({bool dropCategory = true}) =>
      JournalEntryEdit(
        attendance: attendance,
        grade: grade,
        bonusPoints: bonusPoints,
        category: dropCategory ? null : category,
      );

  /// This edit with [other] on top: its fields win where it has them.
  JournalEntryEdit merge(JournalEntryEdit other) => JournalEntryEdit(
    attendance: other.attendance ?? attendance,
    grade: other.grade ?? grade,
    bonusPoints: other.bonusPoints ?? bonusPoints,
    comment: other.comment ?? comment,
    category: other.category ?? category,
  );
}
