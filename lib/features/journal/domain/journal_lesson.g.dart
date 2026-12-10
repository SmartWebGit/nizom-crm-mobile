// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_lesson.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalLesson _$JournalLessonFromJson(Map<String, dynamic> json) =>
    _JournalLesson(
      id: (json['id'] as num?)?.toInt() ?? 0,
      date: parseDate(json['lessonDate']),
      weekday: journalWeekday(json['dayOfWeek']),
      type: LessonType.fromValue(json['lessonType']),
      status: LessonStatus.fromValue(json['status']),
      canEdit: json['canEdit'] as bool? ?? false,
      canSetHeld: json['canSetHeld'] as bool? ?? false,
      mentorId: (json['mentorId'] as num?)?.toInt(),
      scheduledMentorId: (json['scheduledMentorId'] as num?)?.toInt(),
      scheduledMentorName: journalText(json['scheduledMentorName']),
      isUnplanned: json['isUnplanned'] as bool? ?? false,
      topic: journalText(json['topic']),
      homework: journalText(json['homework']),
    );
