import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_cell_change.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

part 'journal_day.freezed.dart';
part 'journal_day.g.dart';

/// One student's cell of the lesson (`students[]` of `GET /api/Journal/{groupId}/lesson`).
@Freezed(toJson: false)
abstract class JournalStudentEntry with _$JournalStudentEntry {
  const factory JournalStudentEntry({
    /// Used only as a list key, never shown.
    @JsonKey(defaultValue: 0) required int studentId,
    @JsonKey(defaultValue: '') required String studentName,

    /// `null`: the student has no cell for this lesson, so there is nothing to edit.
    int? entryId,
    @JsonKey(fromJson: journalPoints) double? grade,
    @JsonKey(fromJson: journalPoints) double? bonusPoints,

    /// `null`: not marked yet.
    @JsonKey(name: 'attendanceStatus', fromJson: AttendanceStatus.fromValue)
    AttendanceStatus? attendance,
    @JsonKey(fromJson: journalText) String? comment,
    @JsonKey(name: 'commentCategory', fromJson: CommentCategory.fromValue)
    CommentCategory? category,

    /// Who marked the cell last, and when; `null` for a student without a cell.
    @JsonKey(fromJson: AuditStamp.tryParse) AuditStamp? audit,
  }) = _JournalStudentEntry;

  const JournalStudentEntry._();

  factory JournalStudentEntry.fromJson(Map<String, dynamic> json) =>
      _$JournalStudentEntryFromJson(json);

  bool get hasEntry => entryId != null;

  /// See [lastCellChange].
  AuditStamp? get lastChange => lastCellChange(
    audit,
    attendance: attendance,
    grade: grade,
    bonusPoints: bonusPoints,
    comment: comment,
  );
}

/// One lesson with its students (`GET /api/Journal/{groupId}/lesson`).
@Freezed(toJson: false)
abstract class JournalDay with _$JournalDay {
  const factory JournalDay({
    @JsonKey(defaultValue: 0) required int lessonId,
    @JsonKey(defaultValue: '') required String groupName,

    /// Calendar day of the lesson (Dushanbe).
    @JsonKey(name: 'lessonDate', fromJson: parseDate) required DateTime? date,
    @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)
    required Weekday? weekday,
    @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)
    required LessonType type,
    @JsonKey(fromJson: LessonStatus.fromValue) required LessonStatus status,
    @JsonKey(defaultValue: false) required bool canEdit,
    @JsonKey(defaultValue: false) required bool canSetHeld,
    @JsonKey(readValue: objectList, defaultValue: <JournalStudentEntry>[])
    required List<JournalStudentEntry> students,
    @JsonKey(fromJson: journalText) String? topic,
    @JsonKey(fromJson: journalText) String? homework,
    @JsonKey(fromJson: journalText) String? mentorName,

    /// Teacher of this lesson; `null` when the payload has none (an old lesson).
    int? mentorId,

    /// `HH:mm`, or `null` when the lesson has no students (and so no time in the payload).
    @JsonKey(readValue: _readLessonTime) String? startTime,
    @JsonKey(readValue: _readLessonTime) String? endTime,
  }) = _JournalDay;

  const JournalDay._();

  factory JournalDay.fromJson(Map<String, dynamic> json) =>
      _$JournalDayFromJson(json);

  /// `14:00 — 15:30`, or `null` when the time is unknown.
  String? get timeRange {
    final start = startTime;
    final end = endTime;
    if (start == null || end == null) return null;
    return '$start — $end';
  }

  /// Whether the lesson day is after today in Dushanbe (the server refuses to mark it as held).
  bool get isInFuture => isAfterDushanbeToday(date);
}

/// The payload has no lesson-level time: every cell carries the same one, so the first cell with a
/// time gives it (`14:00:00` -> `14:00`).
Object? _readLessonTime(Map<dynamic, dynamic> json, String key) {
  final cells = objectList(json, 'students') as List<Map<String, dynamic>>?;
  for (final cell in cells ?? const <Map<String, dynamic>>[]) {
    final time = shortTime(cell[key]);
    if (time.isNotEmpty) return time;
  }
  return null;
}
