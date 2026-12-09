// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_recent_lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentRecentLesson _$StudentRecentLessonFromJson(Map<String, dynamic> json) =>
    _StudentRecentLesson(
      date: parseDate(json['date']),
      startTime: nonEmptyString(json['startTime']),
      groupId: (json['groupId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      subjectName: nonEmptyString(json['subjectName']),
      topic: nonEmptyString(json['topic']),
      homework: nonEmptyString(json['homework']),
      attendanceStatus: AttendanceStatus.fromValue(json['attendanceStatus']),
      grade: json['grade'] as num?,
      bonusPoints: json['bonusPoints'] as num?,
    );
