// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cluster_subgroup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClusterSubgroup _$ClusterSubgroupFromJson(Map<String, dynamic> json) =>
    _ClusterSubgroup(
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? '',
      mentors:
          (_readMentors(json, 'mentors') as List<dynamic>?)
              ?.map((e) => GroupMentor.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      classroomName: json['classroomName'] as String?,
      lessonDays: json['lessonDays'] == null
          ? const {}
          : _parseLessonDays(json['lessonDays']),
      lessonStartTime: json['lessonStartTime'] as String?,
      byDates: json['useExplicitLessonDates'] as bool? ?? false,
      scheduleExpired: json['scheduleExpired'] as bool? ?? false,
      status: GroupStatus.fromValue(json['status']),
    );
