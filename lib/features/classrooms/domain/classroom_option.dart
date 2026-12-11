import 'package:freezed_annotation/freezed_annotation.dart';

part 'classroom_option.freezed.dart';
part 'classroom_option.g.dart';

/// A classroom to pick in the group form (`GET /api/Classroom`): the name, and whether it may take
/// a new group at all.
@Freezed(toJson: false)
abstract class ClassroomOption with _$ClassroomOption {
  const factory ClassroomOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(defaultValue: true) required bool isActive,
  }) = _ClassroomOption;

  factory ClassroomOption.fromJson(Map<String, dynamic> json) =>
      _$ClassroomOptionFromJson(json);
}
