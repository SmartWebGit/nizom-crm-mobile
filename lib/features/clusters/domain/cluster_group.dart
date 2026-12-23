import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';

part 'cluster_group.freezed.dart';
part 'cluster_group.g.dart';

/// A cluster group: one roster of students who study several subjects, each subject in its own
/// [ClusterSubgroup]. `GET /api/ClusterGroup/filter` and `GET /api/ClusterGroup/{id}`; same shape
/// as `ClusterGroup` in the web's `types/clusterGroup.ts`.
@Freezed(toJson: false)
abstract class ClusterGroup with _$ClusterGroup {
  const factory ClusterGroup({
    @JsonKey(defaultValue: 0) required int id,
    @JsonKey(defaultValue: '') required String name,

    /// The program the group studies by.
    @JsonKey(defaultValue: '') required String clusterName,

    /// The program's id, for the staff (the subjects of a new subgroup come from it).
    @JsonKey(defaultValue: 0) required int clusterId,
    String? description,

    /// Activated: the students were charged and the journals of its subgroups began.
    @Default(false) bool started,
    @JsonKey(defaultValue: 0) required int studentCount,

    /// Known even when the list comes without [subgroups].
    @JsonKey(readValue: _readSubgroupCount, defaultValue: 0)
    required int subgroupCount,
    @JsonKey(readValue: objectList)
    @Default([])
    List<ClusterSubgroup> subgroups,
    @JsonKey(fromJson: GroupStatus.fromValue) GroupStatus? status,
    @JsonKey(fromJson: parseDate) DateTime? startDate,
    @JsonKey(fromJson: parseDate) DateTime? endDate,

    /// Whole months from the start (or the billing start) to the end.
    int? durationMonth,

    /// The day payment periods count from; `null`: from the launch, or a group launched under the
    /// old rules (`nizom-docs/api/clusters.md` §14).
    @JsonKey(fromJson: parseDate) DateTime? billingStartDate,
    @JsonKey(name: 'photoPath', fromJson: fileUrl) String? imageUrl,
  }) = _ClusterGroup;

  const ClusterGroup._();

  factory ClusterGroup.fromJson(Map<String, dynamic> json) =>
      _$ClusterGroupFromJson(json);

  /// The subgroups among [groupIds] (the groups the person teaches).
  List<ClusterSubgroup> subgroupsIn(Set<int> groupIds) => [
    for (final subgroup in subgroups)
      if (groupIds.contains(subgroup.groupId)) subgroup,
  ];
}

/// `subgroupCount`, else how many subgroups came in the list.
Object? _readSubgroupCount(Map<dynamic, dynamic> json, String key) =>
    json['subgroupCount'] ?? (objectList(json, 'subgroups') as List?)?.length;
