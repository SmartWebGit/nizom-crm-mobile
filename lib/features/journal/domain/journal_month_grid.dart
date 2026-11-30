import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';

/// One student's cell of one lesson (`progresses[].studentEntries[]` of
/// `GET /api/Journal/{groupId}/month`).
class JournalCell {
  const JournalCell({
    required this.entryId,
    required this.lessonId,
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
    this.audit,
  });

  factory JournalCell.fromJson(Map<String, dynamic> json) => JournalCell(
    entryId: (json['id'] as num?)?.toInt() ?? 0,
    lessonId: (json['lessonId'] as num?)?.toInt() ?? 0,
    attendance: AttendanceStatus.fromValue(json['attendanceStatus']),
    grade: _points(json['grade']),
    bonusPoints: _points(json['bonusPoints']),
    comment: journalText(json['comment']),
    category: CommentCategory.fromValue(json['commentCategory']),
    audit: AuditStamp.tryParse(json['audit']),
  );

  /// The cell's own id: what `PATCH /api/Journal/entry/{id}` needs. Never shown.
  final int entryId;
  final int lessonId;

  /// `null`: not marked yet.
  final AttendanceStatus? attendance;

  /// `null`: no grade. The month payload sends `0` for that, and `0` is not a grade here.
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  /// Who marked the cell last, and when.
  final AuditStamp? audit;

  bool get hasComment => comment != null;

  /// `0` and a missing value are both "none".
  static double? _points(Object? value) {
    final number = (value as num?)?.toDouble();
    return number == null || number <= 0 ? null : number;
  }
}

/// A student's row of the month: the cells by lesson and the total of the month.
class JournalGridStudent {
  const JournalGridStudent({
    required this.studentId,
    required this.name,
    required this.totalPoints,
    required this.cells,
  });

  factory JournalGridStudent.fromJson(Map<String, dynamic> json) {
    final raw = json['studentEntries'];
    final cells = <int, JournalCell>{};
    if (raw is List) {
      for (final item in raw) {
        if (item is! Map<String, dynamic>) continue;
        final cell = JournalCell.fromJson(item);
        cells[cell.lessonId] = cell;
      }
    }
    return JournalGridStudent(
      studentId: (json['studentId'] as num?)?.toInt() ?? 0,
      name: json['studentName'] as String? ?? '',
      totalPoints: (json['monthlyTotalScores'] as num?)?.toDouble() ?? 0,
      cells: cells,
    );
  }

  /// Used only as a list key, never shown.
  final int studentId;
  final String name;

  /// Sum of grades and bonus points of the month, as the server counts it.
  final double totalPoints;

  /// By lesson id. A lesson the student has no cell in is missing.
  final Map<int, JournalCell> cells;

  /// Present or late out of the marked lessons where the student was expected (an excused absence
  /// is not counted either way). `null`: nothing marked yet this month.
  int? get attendancePercent {
    var came = 0;
    var absent = 0;
    for (final cell in cells.values) {
      switch (cell.attendance) {
        case AttendanceStatus.present || AttendanceStatus.late:
          came++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.excused || null:
          break;
      }
    }
    final counted = came + absent;
    return counted == 0 ? null : (came * 100 / counted).round();
  }
}

/// The month as a table (`GET /api/Journal/{groupId}/month`): the lessons are the columns, the
/// students the rows.
class JournalMonthGrid {
  const JournalMonthGrid({
    required this.groupName,
    required this.year,
    required this.month,
    required this.lessons,
    required this.students,
  });

  factory JournalMonthGrid.fromJson(Map<String, dynamic> json) {
    final rawLessons = json['lessons'];
    final rawStudents = json['progresses'];
    return JournalMonthGrid(
      groupName: json['groupName'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      lessons: [
        if (rawLessons is List)
          for (final item in rawLessons)
            if (item is Map<String, dynamic>) JournalLesson.fromJson(item),
      ],
      students: [
        if (rawStudents is List)
          for (final item in rawStudents)
            if (item is Map<String, dynamic>) JournalGridStudent.fromJson(item),
      ],
    );
  }

  final String groupName;
  final int year;
  final int month;

  /// In date order, as the API sends them.
  final List<JournalLesson> lessons;
  final List<JournalGridStudent> students;

  /// Nothing to draw: no lessons or no students.
  bool get isEmpty => lessons.isEmpty || students.isEmpty;
}
