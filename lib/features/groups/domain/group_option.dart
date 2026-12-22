import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'group_option.freezed.dart';
part 'group_option.g.dart';

/// A course group to pick: its id, name, status and course, read from the group itself.
@Freezed(toJson: false)
abstract class GroupOption with _$GroupOption {
  const factory GroupOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,

    /// `course.id`; `null` when the list carries no course.
    @JsonKey(readValue: _readCourseId, fromJson: looseInt) int? courseId,

    /// `center.id`: a SuperAdmin's list holds the groups of every branch.
    @JsonKey(readValue: _readCenterId, fromJson: looseInt) int? centerId,
  }) = _GroupOption;

  factory GroupOption.fromJson(Map<String, dynamic> json) =>
      _$GroupOptionFromJson(json);
}

Object? _readCenterId(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json['center'])?['id'];

/// `course.id`: the API nests it.
Object? _readCourseId(Map<dynamic, dynamic> json, String key) =>
    jsonObject(json['course'])?['id'];
