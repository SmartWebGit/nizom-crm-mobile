import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

part 'journal_lesson.freezed.dart';
part 'journal_lesson.g.dart';

/// A lesson in the month strip (`GET /api/Journal/{groupId}/lessons`, same fields as `lessons[]` of
/// the month grid). `canEdit` / `canSetHeld` are computed by the server for the current user.
@Freezed(toJson: false)
abstract class JournalLesson with _$JournalLesson {
  const factory JournalLesson({
    @JsonKey(defaultValue: 0) required int id,

    /// Calendar day of the lesson (Dushanbe). `null` if the payload has no usable date.
    @JsonKey(name: 'lessonDate', fromJson: parseDate) required DateTime? date,
    @JsonKey(name: 'dayOfWeek', fromJson: journalWeekday)
    required Weekday? weekday,
    @JsonKey(name: 'lessonType', fromJson: LessonType.fromValue)
    required LessonType type,
    @JsonKey(fromJson: LessonStatus.fromValue) required LessonStatus status,
    @JsonKey(defaultValue: false) required bool canEdit,
    @JsonKey(defaultValue: false) required bool canSetHeld,

    /// Who teaches the lesson (is paid for it).
    int? mentorId,

    /// The teacher by the schedule (since 2026-11-26). Another than [mentorId]: a substitution.
    int? scheduledMentorId,
    @JsonKey(fromJson: journalText) String? scheduledMentorName,

    /// An extra lesson outside the schedule (journal.md §11).
    @Default(false) bool isUnplanned,

    /// What the lesson was about and the homework given; only the month grid sends them.
    @JsonKey(fromJson: journalText) String? topic,
    @JsonKey(fromJson: journalText) String? homework,
  }) = _JournalLesson;

  const JournalLesson._();

  factory JournalLesson.fromJson(Map<String, dynamic> json) =>
      _$JournalLessonFromJson(json);

  /// Whether the lesson day is after today in Dushanbe: such a lesson is only shown.
  bool get isInFuture => isAfterDushanbeToday(date);

  /// Another teacher than the scheduled one gives this lesson. Lessons from before 2026-11-26 have
  /// the same teacher in both fields, so they are never shown as substituted.
  bool get isSubstituted =>
      mentorId != null &&
      scheduledMentorId != null &&
      mentorId != scheduledMentorId;
}

/// The text of a payload field, or `null` when it is missing or blank.
String? journalText(Object? value) {
  if (value is! String) return null;
  return value.trim().isEmpty ? null : value;
}

/// `dayOfWeek` (1 Monday … 7 Sunday) of a journal payload.
Weekday? journalWeekday(Object? value) =>
    Weekday.fromNumber(value is num ? value.toInt() : null);

/// A grade or bonus of a cell. `0` and a missing value are both "none": the server sends `0` for a
/// cell nobody graded.
double? journalPoints(Object? value) {
  final number = value is num ? value.toDouble() : null;
  return number == null || number <= 0 ? null : number;
}
