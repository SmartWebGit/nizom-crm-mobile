import 'package:freezed_annotation/freezed_annotation.dart';

part 'mentor_assignment.freezed.dart';
part 'mentor_assignment.g.dart';

/// One extra teacher of a group (`GetMentorGroupDto`, `nizom-docs/api/mentor-groups.md`). The
/// group's main teacher is not here unless assigned separately. A paused one ([isActive] `false`)
/// does not see the group.
@Freezed(toJson: false)
abstract class MentorAssignment with _$MentorAssignment {
  const factory MentorAssignment({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: 0) required int mentorId,
    @JsonKey(defaultValue: '') required String mentorName,
    @JsonKey(defaultValue: true) required bool isActive,
  }) = _MentorAssignment;

  factory MentorAssignment.fromJson(Map<String, dynamic> json) =>
      _$MentorAssignmentFromJson(json);
}
