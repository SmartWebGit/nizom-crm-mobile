// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_study_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudentStudySummary _$StudentStudySummaryFromJson(Map<String, dynamic> json) =>
    _StudentStudySummary(
      attendanceRatePercent: json['attendanceRatePercent'] as num? ?? 0,
      presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
      lateCount: (json['lateCount'] as num?)?.toInt() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      excusedCount: (json['excusedCount'] as num?)?.toInt() ?? 0,
      averageGrade: json['averageGrade'] as num?,
      scoredLessonsCount: (json['scoredLessonsCount'] as num?)?.toInt() ?? 0,
      activeGroupsCount: (json['activeGroupsCount'] as num?)?.toInt() ?? 0,
      studyingSince: parseDate(json['studyingSince']),
    );
