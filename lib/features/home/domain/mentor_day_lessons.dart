import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/day_lesson_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'mentor_day_lessons.freezed.dart';
part 'mentor_day_lessons.g.dart';

/// One lesson of the day from `GET /api/Dashboard/today-lessons` (`nizom-docs/api/dashboard.md`).
/// For a mentor the backend sends only the lessons he gives himself: a lesson where he stands in
/// for another teacher is here, one where someone stands in for him is not.
@Freezed(toJson: false)
abstract class DayLesson with _$DayLesson {
  const factory DayLesson({
    @JsonKey(defaultValue: 0) required int lessonId,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,

    /// Who gives this lesson (is paid for it).
    int? mentorId,
    @JsonKey(fromJson: nonEmptyString) String? mentorName,

    /// The teacher by the schedule (since 2026-12-06). Another than [mentorId]: a substitution.
    int? scheduledMentorId,
    @JsonKey(fromJson: nonEmptyString) String? scheduledMentorName,

    /// An extra lesson outside the schedule (`POST /Journal/{groupId}/lesson`).
    @Default(false) bool isUnplanned,
    @JsonKey(fromJson: nonEmptyString) String? classroomName,
    @JsonKey(fromJson: parseDate) DateTime? lessonDate,

    /// `HH:mm:ss`, from the group's schedule.
    @JsonKey(defaultValue: '') required String startTime,
    @JsonKey(defaultValue: '') required String endTime,

    /// Marked as held, by attendance or by hand (since 2026-12-07): it counts for the salary.
    @Default(false) bool isHeld,

    /// Topic and homework filled or not; staff see it on their home.
    @JsonKey(fromJson: DayLessonStatus.fromValue) DayLessonStatus? status,
  }) = _DayLesson;

  const DayLesson._();

  factory DayLesson.fromJson(Map<String, dynamic> json) =>
      _$DayLessonFromJson(json);

  /// The mentor stands in for [scheduledMentorName]. Lessons from before 2026-11-26 have the same
  /// teacher in both fields, so they are never a substitution.
  bool get isSubstitution =>
      mentorId != null &&
      scheduledMentorId != null &&
      mentorId != scheduledMentorId;
}

/// A past lesson of the mentor that nobody marked as held, from `GET /api/Journal/unmarked-lessons`
/// (`nizom-docs/api/journal.md` §13.1): it is not paid until it is marked.
@Freezed(toJson: false)
abstract class UnmarkedLesson with _$UnmarkedLesson {
  const factory UnmarkedLesson({
    @JsonKey(defaultValue: 0) required int lessonId,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(fromJson: parseDate) DateTime? lessonDate,
    @Default(false) bool isUnplanned,

    /// The teacher of the lesson (a substitute, else the group's teacher): who is not paid yet.
    @JsonKey(fromJson: nonEmptyString) String? mentorName,

    /// Students in the lesson's journal; `0` still counts as a lesson to pay.
    @Default(0) int studentsCount,
  }) = _UnmarkedLesson;

  factory UnmarkedLesson.fromJson(Map<String, dynamic> json) =>
      _$UnmarkedLessonFromJson(json);
}

/// The first page of [UnmarkedLesson]s (newest first) and how many there are in all.
class UnmarkedLessons {
  const UnmarkedLessons({required this.lessons, required this.total});

  static const UnmarkedLessons none = UnmarkedLessons(lessons: [], total: 0);

  final List<UnmarkedLesson> lessons;
  final int total;
}
