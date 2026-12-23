import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';

import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';

/// Changes to one student's cell: an element of `entries[]` in `PATCH /api/Journal/lesson/{id}/batch`,
/// or the body of `PATCH /api/Journal/entry/{id}` for a single cell.
/// A `null` field is left out of the request, which the API reads as "do not change".
class JournalEntryUpdate {
  const JournalEntryUpdate({
    required this.entryId,
    this.grade,
    this.bonusPoints,
    this.attendance,
    this.comment,
    this.category,
  });

  final int entryId;

  /// 0..100.
  final double? grade;

  /// 0..30.
  final double? bonusPoints;
  final AttendanceStatus? attendance;

  /// An empty comment does not erase the saved one (API rule), so it is not sent.
  final String? comment;
  final CommentCategory? category;

  /// The cell's fields without its id: the body of `PATCH /api/Journal/entry/{entryId}`.
  Map<String, dynamic> toBody() => {
    'grade': ?grade,
    'bonusPoints': ?bonusPoints,
    if (attendance != null) 'attendanceStatus': attendance!.value,
    if (comment != null && comment!.isNotEmpty) 'comment': comment,
    if (category != null) 'commentCategory': category!.value,
  };

  /// An element of `entries[]` of the batch request.
  Map<String, dynamic> toJson() => {'entryId': entryId, ...toBody()};

  /// Nothing to send.
  bool get isEmpty => toBody().isEmpty;
}

/// Body of `PATCH /api/Journal/lesson/{id}/batch`: the lesson's text, its type and teacher, and its
/// changed cells, in one request.
class JournalLessonUpdate {
  const JournalLessonUpdate({
    this.topic,
    this.homework,
    this.lessonType,
    this.confirmGradeReset = false,
    this.mentorId,
    this.confirmMentorConflict = false,
    this.entries = const [],
  });

  /// `null`: do not change; `''`: clear.
  final String? topic;
  final String? homework;

  /// `null`: do not change. Every cell of the lesson gets the new scale with it.
  final LessonType? lessonType;

  /// Set once the user has accepted that the grades of an exam are reset when it becomes another
  /// lesson. Without it the server refuses the change (409) and saves nothing.
  final bool confirmGradeReset;

  /// `null`: do not change. Only staff may send it: the API answers 403 to a mentor.
  final int? mentorId;

  /// Set once the user has accepted that the new teacher teaches another group at the same time.
  /// Without it the server refuses the change (409) and saves nothing.
  final bool confirmMentorConflict;

  final List<JournalEntryUpdate> entries;

  bool get isEmpty =>
      topic == null &&
      homework == null &&
      lessonType == null &&
      mentorId == null &&
      entries.isEmpty;

  Map<String, dynamic> toJson() => {
    'topic': ?topic,
    'homework': ?homework,
    if (lessonType != null) ...{
      'lessonType': lessonType!.value,
      if (confirmGradeReset) 'confirmGradeReset': true,
    },
    if (mentorId != null) ...{
      'mentorId': mentorId,
      'confirmMentorConflict': confirmMentorConflict,
    },
    if (entries.isNotEmpty) 'entries': [for (final e in entries) e.toJson()],
  };
}
