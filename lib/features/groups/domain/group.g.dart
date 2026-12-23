// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GroupMentor _$GroupMentorFromJson(Map<String, dynamic> json) => _GroupMentor(
  id: (json['id'] as num?)?.toInt() ?? 0,
  fullName: json['fullName'] as String? ?? '',
);

_GroupClassroom _$GroupClassroomFromJson(Map<String, dynamic> json) =>
    _GroupClassroom(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
    );

_Group _$GroupFromJson(Map<String, dynamic> json) => _Group(
  id: (json['id'] as num?)?.toInt() ?? 0,
  name: json['name'] as String? ?? '',
  mentor: _parseMentor(json['mentor']),
  lessonDays: _parseLessonDays(json['lessonDays']),
  lessonStartTime: shortTime(json['lessonStartTime']),
  lessonEndTime: shortTime(json['lessonEndTime']),
  currentWeek: (json['currentWeek'] as num?)?.toInt() ?? 0,
  totalWeeks: (json['totalWeeks'] as num?)?.toInt() ?? 0,
  currentStudentsCount: (json['currentStudentsCount'] as num?)?.toInt() ?? 0,
  isCluster: json['isCluster'] as bool? ?? false,
  description: nonEmptyString(json['description']),
  status: GroupStatus.fromValue(json['status']),
  startDate: parseDate(json['startDate']),
  endDate: parseDate(json['endDate']),
  started: json['started'] as bool? ?? false,
  billingStartDate: parseDate(json['billingStartDate']),
  billingPeriod: _parseBilling(json['billingPeriod']),
  durationMonth: looseInt(json['durationMonth']),
  courseName: _readCourseName(json, 'courseName') as String?,
  courseId: looseInt(_readCourseId(json, 'courseId')),
  clusterGroupName: json['clusterGroupName'] as String?,
  clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
  imageUrl: fileUrl(json['imagePath']),
  classroom: _parseClassroom(json['classroom']),
);
