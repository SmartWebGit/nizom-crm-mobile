import 'package:freezed_annotation/freezed_annotation.dart';

part 'mentor_option.freezed.dart';
part 'mentor_option.g.dart';

/// A teacher to pick in a form (`GET /api/Mentor/simple`): the id, the full name and whether a
/// payroll contract is in force today, without which the teacher cannot be given a group.
@Freezed(toJson: false)
abstract class MentorOption with _$MentorOption {
  const MentorOption._();

  const factory MentorOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,

    /// Missing in older answers: then the server is the one to say no.
    @JsonKey(defaultValue: true) required bool hasActiveContract,

    /// `ActiveStatus`: 0 works here, 1 dismissed. Only in `GET /Mentor/paginated`; missing means
    /// active.
    @Default(0) int activeStatus,
  }) = _MentorOption;

  bool get isActive => activeStatus == 0;

  factory MentorOption.fromJson(Map<String, dynamic> json) =>
      _$MentorOptionFromJson(json);
}
