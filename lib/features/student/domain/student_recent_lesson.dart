import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'student_recent_lesson.freezed.dart';
part 'student_recent_lesson.g.dart';

/// A past lesson of the signed-in student with its topic, homework and the student's own mark
/// (`GET /api/Student/{id}/recent-lessons`, `nizom-docs/api/students.md` §12.1).
@Freezed(toJson: false)
abstract class StudentRecentLesson with _$StudentRecentLesson {
  const factory StudentRecentLesson({
    @JsonKey(fromJson: parseDate) DateTime? date,
    @JsonKey(fromJson: nonEmptyString) String? startTime,
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: '') required String groupName,
    @JsonKey(fromJson: nonEmptyString) String? subjectName,
    @JsonKey(fromJson: nonEmptyString) String? topic,
    @JsonKey(fromJson: nonEmptyString) String? homework,

    /// `null`: the teacher has not marked the student yet.
    @JsonKey(fromJson: AttendanceStatus.fromValue)
    AttendanceStatus? attendanceStatus,
    num? grade,
    num? bonusPoints,
  }) = _StudentRecentLesson;

  const StudentRecentLesson._();

  factory StudentRecentLesson.fromJson(Map<String, dynamic> json) =>
      _$StudentRecentLessonFromJson(json);

  /// The subject of a cluster, else the group.
  String get title => subjectName ?? groupName;
}
