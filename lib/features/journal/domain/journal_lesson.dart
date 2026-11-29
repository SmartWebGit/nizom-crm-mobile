import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';

/// A lesson in the month strip (`GET /api/Journal/{groupId}/lessons`, same fields as `lessons[]` of
/// the month grid). `canEdit` / `canSetHeld` are computed by the server for the current user.
class JournalLesson {
  const JournalLesson({
    required this.id,
    required this.date,
    required this.weekday,
    required this.type,
    required this.status,
    required this.canEdit,
    required this.canSetHeld,
  });

  factory JournalLesson.fromJson(Map<String, dynamic> json) => JournalLesson(
    id: (json['id'] as num?)?.toInt() ?? 0,
    date: parseDate(json['lessonDate']),
    weekday: Weekday.fromNumber((json['dayOfWeek'] as num?)?.toInt()),
    type: LessonType.fromValue(json['lessonType']),
    status: LessonStatus.fromValue(json['status']),
    canEdit: json['canEdit'] as bool? ?? false,
    canSetHeld: json['canSetHeld'] as bool? ?? false,
  );

  final int id;

  /// Calendar day of the lesson (Dushanbe). `null` if the payload has no usable date.
  final DateTime? date;
  final Weekday? weekday;
  final LessonType type;
  final LessonStatus status;
  final bool canEdit;
  final bool canSetHeld;

  /// Whether the lesson day is after today in Dushanbe: such a lesson is only shown.
  bool get isInFuture => isAfterDushanbeToday(date);
}

/// The text of a payload field, or `null` when it is missing or blank.
String? journalText(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}
