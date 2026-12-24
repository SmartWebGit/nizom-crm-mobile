import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'student_upcoming_lesson.freezed.dart';
part 'student_upcoming_lesson.g.dart';

/// One coming lesson of a student (`GET /api/Student/{id}/upcoming-lessons`,
/// `nizom-docs/api/students.md` §12): from the journal, or from the group's timetable when the
/// journal of that month is not made yet ([isPlanned]).
@Freezed(toJson: false)
abstract class StudentUpcomingLesson with _$StudentUpcomingLesson {
  const factory StudentUpcomingLesson({
    @JsonKey(fromJson: parseDate) DateTime? date,

    /// `HH:mm:ss` wall clock of the center; `null` when the group has no time.
    @JsonKey(fromJson: nonEmptyString) String? startTime,
    @JsonKey(fromJson: nonEmptyString) String? endTime,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(defaultValue: false) required bool isCluster,
    int? clusterGroupId,
    @JsonKey(fromJson: nonEmptyString) String? clusterGroupName,

    /// The subject of a cluster subgroup.
    @JsonKey(fromJson: nonEmptyString) String? subjectName,
    @JsonKey(fromJson: nonEmptyString) String? classroomName,

    /// Who teaches it, a substitute included.
    @JsonKey(fromJson: nonEmptyString) String? mentorName,
    @JsonKey(fromJson: nonEmptyString) String? topic,
    @JsonKey(defaultValue: false) required bool isPlanned,
  }) = _StudentUpcomingLesson;

  const StudentUpcomingLesson._();

  factory StudentUpcomingLesson.fromJson(Map<String, dynamic> json) =>
      _$StudentUpcomingLessonFromJson(json);

  /// What the student calls this lesson: the subject of a cluster, else the group.
  String get title => subjectName ?? groupName;
}
