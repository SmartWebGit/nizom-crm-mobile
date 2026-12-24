// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_upcoming_lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentUpcomingLesson _$StudentUpcomingLessonFromJson(
  Map<String, dynamic> json,
) => _StudentUpcomingLesson(
  date: parseDate(json['date']),
  startTime: nonEmptyString(json['startTime']),
  endTime: nonEmptyString(json['endTime']),
  groupId: (json['groupId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  isCluster: json['isCluster'] as bool? ?? false,
  clusterGroupId: (json['clusterGroupId'] as num?)?.toInt(),
  clusterGroupName: nonEmptyString(json['clusterGroupName']),
  subjectName: nonEmptyString(json['subjectName']),
  classroomName: nonEmptyString(json['classroomName']),
  mentorName: nonEmptyString(json['mentorName']),
  topic: nonEmptyString(json['topic']),
  isPlanned: json['isPlanned'] as bool? ?? false,
);
