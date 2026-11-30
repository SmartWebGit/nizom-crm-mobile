import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';

/// A cluster group: one roster of students who study several subjects, each subject in its own
/// [ClusterSubgroup]. `GET /api/ClusterGroup/filter` and `GET /api/ClusterGroup/{id}`; same shape
/// as `ClusterGroup` in the web's `types/clusterGroup.ts`.
class ClusterGroup {
  const ClusterGroup({
    required this.id,
    required this.name,
    required this.clusterName,
    required this.studentCount,
    required this.subgroupCount,
    this.subgroups = const [],
    this.status,
    this.startDate,
    this.endDate,
  });

  factory ClusterGroup.fromJson(Map<String, dynamic> json) {
    final list = json['subgroups'];
    final subgroups = [
      if (list is List)
        for (final item in list.whereType<Map<String, dynamic>>())
          ClusterSubgroup.fromJson(item),
    ];
    return ClusterGroup(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      clusterName: json['clusterName'] as String? ?? '',
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      subgroupCount:
          (json['subgroupCount'] as num?)?.toInt() ?? subgroups.length,
      subgroups: subgroups,
      status: GroupStatus.fromValue(json['status']),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
    );
  }

  final int id;
  final String name;

  /// The program the group studies by.
  final String clusterName;
  final int studentCount;

  /// Known even when the list comes without [subgroups].
  final int subgroupCount;
  final List<ClusterSubgroup> subgroups;
  final GroupStatus? status;
  final DateTime? startDate;
  final DateTime? endDate;

  /// The subgroups among [groupIds] (the groups the person teaches).
  List<ClusterSubgroup> subgroupsIn(Set<int> groupIds) => [
    for (final subgroup in subgroups)
      if (groupIds.contains(subgroup.groupId)) subgroup,
  ];
}
