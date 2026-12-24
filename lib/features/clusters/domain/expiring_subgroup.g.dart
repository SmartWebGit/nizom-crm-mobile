// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expiring_subgroup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ExpiringSubgroup _$ExpiringSubgroupFromJson(Map<String, dynamic> json) =>
    _ExpiringSubgroup(
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      clusterGroupId: (json['clusterGroupId'] as num?)?.toInt() ?? 0,
      clusterGroupName: json['clusterGroupName'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      mentorName: nonEmptyString(json['mentorName']),
      endDate: parseDate(json['endDate']),
      scheduleExpired: json['scheduleExpired'] as bool? ?? false,
      started: json['started'] as bool? ?? true,
    );
