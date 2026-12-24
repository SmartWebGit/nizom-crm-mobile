import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';

/// One student's cell as the entry sheet holds it: [saved] when it opens, edited later.
class JournalEntryValues {
  const JournalEntryValues({
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  /// `null`: not marked yet.
  final AttendanceStatus? attendance;

  /// `null` or `0`: no grade.
  final double? grade;
  final double? bonusPoints;

  /// As typed; trimmed when compared.
  final String? comment;
  final CommentCategory? category;
}

/// Sends what the entry sheet changed. Throws `ApiException` to keep the sheet open with the reason.
typedef JournalEntrySave = Future<void> Function(JournalEntryResult result);

/// What the entry sheet changed. A field is `null` when the person left it alone, so only real
/// changes are carried (a comment sent again would change its author on the server).
class JournalEntryResult {
  const JournalEntryResult({
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  /// The difference between the [saved] cell and the [edited] one.
  ///
  /// [canClear]: the sheet saves on its own, so a value the person took away is sent as `0` (the
  /// API reads `null` as "do not change", and the web clears a cell the same way). Without it there
  /// is no way to unset a value, so it stays "unchanged".
  ///
  /// [editAttendance]: the attendance can be changed here, so marking a student absent zeroes the
  /// grade and the bonus they had.
  factory JournalEntryResult.between({
    required JournalEntryValues saved,
    required JournalEntryValues edited,
    required bool canClear,
    required bool editAttendance,
  }) {
    double? changed(double? now, double? before) {
      if (now != null && now > 0) return now != before ? now : null;
      return canClear && (before ?? 0) > 0 ? 0 : null;
    }

    double? zeroed(double? before) => (before ?? 0) > 0 ? 0 : null;

    double? grade;
    double? bonus;
    if (edited.attendance.allowsGrade) {
      grade = changed(edited.grade, saved.grade);
      bonus = changed(edited.bonusPoints, saved.bonusPoints);
    } else if (edited.attendance == AttendanceStatus.absent && editAttendance) {
      grade = zeroed(saved.grade);
      bonus = zeroed(saved.bonusPoints);
    }

    final comment = edited.comment?.trim() ?? '';
    return JournalEntryResult(
      attendance: edited.attendance != saved.attendance
          ? edited.attendance
          : null,
      grade: grade,
      bonusPoints: bonus,
      comment: comment.isNotEmpty && comment != (saved.comment ?? '')
          ? comment
          : null,
      category: edited.category != saved.category ? edited.category : null,
    );
  }

  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  /// The person pressed the button without changing anything.
  bool get isEmpty =>
      attendance == null &&
      grade == null &&
      bonusPoints == null &&
      comment == null &&
      category == null;
}
