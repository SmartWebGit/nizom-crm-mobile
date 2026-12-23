// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cluster_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClusterGroup _$ClusterGroupFromJson(Map<String, dynamic> json) =>
    _ClusterGroup(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      clusterName: json['clusterName'] as String? ?? '',
      clusterId: (json['clusterId'] as num?)?.toInt() ?? 0,
      description: json['description'] as String?,
      started: json['started'] as bool? ?? false,
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      subgroupCount:
          (_readSubgroupCount(json, 'subgroupCount') as num?)?.toInt() ?? 0,
      subgroups:
          (objectList(json, 'subgroups') as List<dynamic>?)
              ?.map((e) => ClusterSubgroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      status: GroupStatus.fromValue(json['status']),
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      durationMonth: (json['durationMonth'] as num?)?.toInt(),
      billingStartDate: parseDate(json['billingStartDate']),
      imageUrl: fileUrl(json['photoPath']),
    );
