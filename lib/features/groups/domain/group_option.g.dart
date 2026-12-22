// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_option.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GroupOption _$GroupOptionFromJson(Map<String, dynamic> json) => _GroupOption(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  status: GroupStatus.fromValue(json['status']),
  courseId: looseInt(_readCourseId(json, 'courseId')),
  centerId: looseInt(_readCenterId(json, 'centerId')),
);
