// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalStudentEntry _$JournalStudentEntryFromJson(Map<String, dynamic> json) =>
    _JournalStudentEntry(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      studentName: json['studentName'] as String? ?? '',
      entryId: (json['entryId'] as num?)?.toInt(),
      grade: journalPoints(json['grade']),
      bonusPoints: journalPoints(json['bonusPoints']),
      attendance: AttendanceStatus.fromValue(json['attendanceStatus']),
      comment: journalText(json['comment']),
      category: CommentCategory.fromValue(json['commentCategory']),
      audit: AuditStamp.tryParse(json['audit']),
    );

_JournalDay _$JournalDayFromJson(Map<String, dynamic> json) => _JournalDay(
  lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
  groupName: json['groupName'] as String? ?? '',
  date: parseDate(json['lessonDate']),
  weekday: journalWeekday(json['dayOfWeek']),
  type: LessonType.fromValue(json['lessonType']),
  status: LessonStatus.fromValue(json['status']),
  canEdit: json['canEdit'] as bool? ?? false,
  canSetHeld: json['canSetHeld'] as bool? ?? false,
  students:
      (objectList(json, 'students') as List<dynamic>?)
          ?.map((e) => JournalStudentEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  topic: journalText(json['topic']),
  homework: journalText(json['homework']),
  mentorName: journalText(json['mentorName']),
  mentorId: (json['mentorId'] as num?)?.toInt(),
  startTime: _readLessonTime(json, 'startTime') as String?,
  endTime: _readLessonTime(json, 'endTime') as String?,
);
