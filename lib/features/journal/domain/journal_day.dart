import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

/// One student's cell of the lesson (`students[]` of `GET /api/Journal/{groupId}/lesson`).
class JournalStudentEntry {
  const JournalStudentEntry({
    required this.studentId,
    required this.studentName,
    this.entryId,
    this.grade,
    this.bonusPoints,
    this.attendance,
    this.comment,
    this.category,
    this.audit,
  });

  factory JournalStudentEntry.fromJson(Map<String, dynamic> json) =>
      JournalStudentEntry(
        studentId: (json['studentId'] as num?)?.toInt() ?? 0,
        studentName: json['studentName'] as String? ?? '',
        entryId: (json['entryId'] as num?)?.toInt(),
        grade: _points(json['grade']),
        bonusPoints: _points(json['bonusPoints']),
        attendance: AttendanceStatus.fromValue(json['attendanceStatus']),
        comment: journalText(json['comment']),
        category: CommentCategory.fromValue(json['commentCategory']),
        audit: AuditStamp.tryParse(json['audit']),
      );

  /// `0` and a missing value are both "none": the server sends `0` for a cell nobody graded, as
  /// in the month table (`JournalCell`).
  static double? _points(Object? value) {
    final number = (value as num?)?.toDouble();
    return number == null || number <= 0 ? null : number;
  }

  /// Used only as a list key, never shown.
  final int studentId;
  final String studentName;

  /// `null`: the student has no cell for this lesson, so there is nothing to edit.
  final int? entryId;
  final double? grade;
  final double? bonusPoints;

  /// `null`: not marked yet.
  final AttendanceStatus? attendance;
  final String? comment;
  final CommentCategory? category;

  /// Who marked the cell last, and when; `null` for a student without a cell.
  final AuditStamp? audit;

  bool get hasEntry => entryId != null;
}

/// One lesson with its students (`GET /api/Journal/{groupId}/lesson`).
class JournalDay {
  const JournalDay({
    required this.lessonId,
    required this.groupName,
    required this.date,
    required this.weekday,
    required this.type,
    required this.status,
    required this.canEdit,
    required this.canSetHeld,
    required this.students,
    this.topic,
    this.homework,
    this.mentorName,
    this.mentorId,
    this.startTime,
    this.endTime,
  });

  factory JournalDay.fromJson(Map<String, dynamic> json) {
    final rawStudents = json['students'];
    final students = <JournalStudentEntry>[
      if (rawStudents is List)
        for (final item in rawStudents)
          if (item is Map<String, dynamic>) JournalStudentEntry.fromJson(item),
    ];
    // The payload has no lesson-level time: every cell carries the same one.
    String? start;
    String? end;
    if (rawStudents is List) {
      for (final item in rawStudents) {
        if (item is! Map<String, dynamic>) continue;
        start ??= _shortTime(item['startTime']);
        end ??= _shortTime(item['endTime']);
      }
    }
    return JournalDay(
      lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
      groupName: json['groupName'] as String? ?? '',
      date: parseDate(json['lessonDate']),
      weekday: Weekday.fromNumber((json['dayOfWeek'] as num?)?.toInt()),
      topic: journalText(json['topic']),
      homework: journalText(json['homework']),
      type: LessonType.fromValue(json['lessonType']),
      mentorName: journalText(json['mentorName']),
      mentorId: (json['mentorId'] as num?)?.toInt(),
      status: LessonStatus.fromValue(json['status']),
      canEdit: json['canEdit'] as bool? ?? false,
      canSetHeld: json['canSetHeld'] as bool? ?? false,
      students: students,
      startTime: start,
      endTime: end,
    );
  }

  final int lessonId;
  final String groupName;

  /// Calendar day of the lesson (Dushanbe).
  final DateTime? date;
  final Weekday? weekday;
  final String? topic;
  final String? homework;
  final LessonType type;
  final String? mentorName;

  /// Teacher of this lesson; `null` when the payload has none (an old lesson).
  final int? mentorId;
  final LessonStatus status;
  final bool canEdit;
  final bool canSetHeld;
  final List<JournalStudentEntry> students;

  /// `HH:mm`, or `null` when the lesson has no students (and so no time in the payload).
  final String? startTime;
  final String? endTime;

  /// `14:00 — 15:30`, or `null` when the time is unknown.
  String? get timeRange {
    final start = startTime;
    final end = endTime;
    if (start == null || end == null) return null;
    return '$start — $end';
  }

  /// Whether the lesson day is after today in Dushanbe (the server refuses to mark it as held).
  bool get isInFuture => isAfterDushanbeToday(date);
}

/// `14:00:00` -> `14:00`; `null` for a missing value.
String? _shortTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return value.length >= 5 ? value.substring(0, 5) : value;
}
