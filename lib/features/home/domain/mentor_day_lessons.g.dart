// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mentor_day_lessons.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DayLesson _$DayLessonFromJson(Map<String, dynamic> json) => _DayLesson(
  lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
  groupId: (json['groupId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  mentorId: (json['mentorId'] as num?)?.toInt(),
  mentorName: nonEmptyString(json['mentorName']),
  scheduledMentorId: (json['scheduledMentorId'] as num?)?.toInt(),
  scheduledMentorName: nonEmptyString(json['scheduledMentorName']),
  isUnplanned: json['isUnplanned'] as bool? ?? false,
  classroomName: nonEmptyString(json['classroomName']),
  lessonDate: parseDate(json['lessonDate']),
  startTime: json['startTime'] as String? ?? '',
  endTime: json['endTime'] as String? ?? '',
  isHeld: json['isHeld'] as bool? ?? false,
  status: DayLessonStatus.fromValue(json['status']),
);

_UnmarkedLesson _$UnmarkedLessonFromJson(Map<String, dynamic> json) =>
    _UnmarkedLesson(
      lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      lessonDate: parseDate(json['lessonDate']),
      isUnplanned: json['isUnplanned'] as bool? ?? false,
      mentorName: nonEmptyString(json['mentorName']),
      studentsCount: (json['studentsCount'] as num?)?.toInt() ?? 0,
    );
