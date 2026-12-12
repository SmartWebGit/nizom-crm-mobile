import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';

part 'group_option.freezed.dart';
part 'group_option.g.dart';

/// A group to pick (`GET /api/Group/simple`): course groups and cluster subgroups the person sees.
@Freezed(toJson: false)
abstract class GroupOption with _$GroupOption {
  const factory GroupOption({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,
  }) = _GroupOption;

  factory GroupOption.fromJson(Map<String, dynamic> json) =>
      _$GroupOptionFromJson(json);
}
