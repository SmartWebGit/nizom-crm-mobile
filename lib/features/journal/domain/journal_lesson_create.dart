import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// Body of `POST /api/Journal/{groupId}/lesson`: a lesson added on a date outside the schedule.
class JournalLessonCreate {
  const JournalLessonCreate({
    required this.date,
    required this.lessonType,
    this.startTime,
    this.endTime,
    this.topic,
    this.mentorId,
    this.reason,
    this.confirmMentorConflict = false,
  });

  /// Calendar day (Dushanbe), sent as `YYYY-MM-DD`.
  final DateTime date;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final String? topic;
  final LessonType lessonType;

  /// `null`: the group's main teacher (staff), or the person themself (a mentor).
  final int? mentorId;

  /// Needed only for a date before today: the API takes 5 to 500 characters for it.
  final String? reason;
  final bool confirmMentorConflict;

  Map<String, dynamic> toJson() => {
    'date': formatApiDate(date),
    if (startTime != null) 'startTime': formatTime(startTime),
    if (endTime != null) 'endTime': formatTime(endTime),
    if (topic != null && topic!.trim().isNotEmpty) 'topic': topic!.trim(),
    'lessonType': lessonType.value,
    'mentorId': mentorId,
    'confirmMentorConflict': confirmMentorConflict,
    if (reason != null) 'reason': reason,
  };
}
