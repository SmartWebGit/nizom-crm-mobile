import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

part 'expiring_subgroup.freezed.dart';
part 'expiring_subgroup.g.dart';

/// A subgroup whose lessons have run out or are about to (`GET
/// /api/ClusterGroup/expiring-subgroups`, `nizom-docs/api/clusters.md`): without new dates it gets
/// no more lessons, and nobody notices until the class comes.
@Freezed(toJson: false)
abstract class ExpiringSubgroup with _$ExpiringSubgroup {
  const factory ExpiringSubgroup({
    /// The subgroup is a group of its own.
    @JsonKey(defaultValue: 0) required int groupId,
    @JsonKey(defaultValue: 0) required int clusterGroupId,
    @JsonKey(defaultValue: '') required String clusterGroupName,
    @JsonKey(defaultValue: '') required String subjectName,
    @JsonKey(fromJson: nonEmptyString) String? mentorName,
    @JsonKey(fromJson: parseDate) DateTime? endDate,

    /// The end is in the past; otherwise it comes within the asked days.
    @Default(false) bool scheduleExpired,

    /// `false`: never activated, so [endDate] is only the default term and says nothing.
    @Default(true) bool started,
  }) = _ExpiringSubgroup;

  factory ExpiringSubgroup.fromJson(Map<String, dynamic> json) =>
      _$ExpiringSubgroupFromJson(json);
}
