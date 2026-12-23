// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_month_grid.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JournalCell _$JournalCellFromJson(Map<String, dynamic> json) => _JournalCell(
  entryId: (json['id'] as num?)?.toInt() ?? 0,
  lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
  attendance: AttendanceStatus.fromValue(json['attendanceStatus']),
  grade: journalPoints(json['grade']),
  bonusPoints: journalPoints(json['bonusPoints']),
  comment: journalText(json['comment']),
  category: CommentCategory.fromValue(json['commentCategory']),
  audit: AuditStamp.tryParse(json['audit']),
);

_JournalGridStudent _$JournalGridStudentFromJson(Map<String, dynamic> json) =>
    _JournalGridStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      name: json['studentName'] as String? ?? '',
      totalPoints: (json['monthlyTotalScores'] as num?)?.toDouble() ?? 0,
      cells: _cellsByLesson(json['studentEntries']),
      membership: json['membership'] == null
          ? StudentMembership.studying
          : StudentMembership.fromValue(json['membership']),
      leftDate: parseDay(json['leftDate']),
    );

_JournalMonthGrid _$JournalMonthGridFromJson(Map<String, dynamic> json) =>
    _JournalMonthGrid(
      groupName: json['groupName'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      lessons:
          (objectList(json, 'lessons') as List<dynamic>?)
              ?.map((e) => JournalLesson.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      students:
          (objectList(json, 'progresses') as List<dynamic>?)
              ?.map(
                (e) => JournalGridStudent.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
