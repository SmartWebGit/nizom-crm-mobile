import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';

import 'comment_category.dart';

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

/// Body of `PATCH /api/Journal/lesson/{id}/batch`: the lesson's text fields and its changed cells.
/// The lesson type and the mentor are not part of the day screen yet, so they are never sent.
class JournalLessonUpdate {
  const JournalLessonUpdate({this.topic, this.homework, this.entries = const []});

  /// `null`: do not change; `''`: clear.
  final String? topic;
  final String? homework;
  final List<JournalEntryUpdate> entries;

  bool get isEmpty => topic == null && homework == null && entries.isEmpty;

  Map<String, dynamic> toJson() => {
    'topic': ?topic,
    'homework': ?homework,
    if (entries.isNotEmpty) 'entries': [for (final e in entries) e.toJson()],
  };
}
