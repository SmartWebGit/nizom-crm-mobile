import 'package:freezed_annotation/freezed_annotation.dart';

part 'mentor_option.freezed.dart';
part 'mentor_option.g.dart';

/// A teacher to pick in a form: only the id and the full name (`GET /api/Mentor/simple`).
@Freezed(toJson: false)
abstract class MentorOption with _$MentorOption {
  const factory MentorOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String fullName,
  }) = _MentorOption;

  factory MentorOption.fromJson(Map<String, dynamic> json) =>
      _$MentorOptionFromJson(json);
}
