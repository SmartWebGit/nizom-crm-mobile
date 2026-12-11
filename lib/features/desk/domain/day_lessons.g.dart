// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_lessons.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DayLessonsSummary _$DayLessonsSummaryFromJson(Map<String, dynamic> json) =>
    _DayLessonsSummary(
      totalLessons: (json['totalLessons'] as num?)?.toInt() ?? 0,
      notStartedCount: (json['notStartedCount'] as num?)?.toInt() ?? 0,
      inProgressCount: (json['inProgressCount'] as num?)?.toInt() ?? 0,
      filledCount: (json['filledCount'] as num?)?.toInt() ?? 0,
      missingCount: (json['missingCount'] as num?)?.toInt() ?? 0,
      incompleteCount: (json['incompleteCount'] as num?)?.toInt() ?? 0,
    );
