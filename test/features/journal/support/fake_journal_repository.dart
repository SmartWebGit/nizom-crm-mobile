import 'dart:async';
import 'dart:typed_data';

import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/grade_reset.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';

/// A journal repository that answers from memory and remembers what it was asked.
/// A lesson date in the year 2000 is always "already started", whatever today is.
class FakeJournalRepository implements JournalRepository {
  FakeJournalRepository({
    List<JournalMonth>? months,
    List<JournalLesson>? lessons,
    JournalDay? day,
    this.monthGrid,
    this.blocks = const [],
  }) : months = months ?? const [JournalMonth(2000, 1)],
       lessons = lessons ?? const [],
       day = day ?? JournalDay.fromJson(sampleDayJson());

  List<JournalMonth> months;

  /// Lesson blocks; empty for an ordinary group, whose journal goes by months.
  List<JournalBlock> blocks;
  List<JournalLesson> lessons;

  /// The periods `getLessons` was asked for.
  final List<JournalPeriod> lessonPeriods = [];

  /// Same for `getMonthGrid`.
  final List<JournalPeriod> gridPeriods = [];
  JournalDay day;

  /// What `getMonthGrid` answers; `null` is a month without lessons (the real API says 404).
  JournalMonthGrid? monthGrid;

  /// Set to make the next calls fail; `null` to let them pass.
  Object? getError;
  Object? saveError;
  Object? heldError;
  Object? createError;

  /// The lesson is an exam with grades: a new type is refused until the body agrees to the reset.
  bool refuseGradeReset = false;

  /// Lessons the queue may not save (closed meanwhile).
  final Set<int> refusedLessons = {};

  /// When set, `getMonths` waits for it (a slow network).
  Completer<void>? monthsGate;

  /// Same for `getMonthGrid`, `getDay`, `saveLesson` and what the offline queue sends.
  Completer<void>? gridGate;
  Completer<void>? dayGate;
  Completer<void>? saveGate;
  Completer<void>? queueGate;

  int monthsLoads = 0;
  int dayLoads = 0;
  int gridLoads = 0;
  final List<(int, JournalLessonUpdate)> saved = [];
  final List<JournalEntryUpdate> savedEntries = [];
  final List<(int, bool)> heldCalls = [];
  final List<(int, JournalLessonCreate)> created = [];
  final List<(int, String?)> cancelled = [];
  final List<(List<int>, bool)> heldBulkCalls = [];

  @override
  Future<List<JournalMonth>> getMonths(int groupId) async {
    monthsLoads++;
    await monthsGate?.future;
    final error = getError;
    if (error != null) throw error;
    return months;
  }

  @override
  Future<List<JournalBlock>> getBlocks(int groupId) async {
    final error = getError;
    if (error != null) throw error;
    return blocks;
  }

  @override
  Future<List<JournalLesson>> getLessons(
    int groupId,
    JournalPeriod period,
  ) async {
    lessonPeriods.add(period);
    final error = getError;
    if (error != null) throw error;
    return lessons;
  }

  @override
  Future<JournalDay> getDay(int groupId, int lessonId) async {
    dayLoads++;
    await dayGate?.future;
    final error = getError;
    if (error != null) throw error;
    return day;
  }

  @override
  Future<JournalMonthGrid?> getMonthGrid(
    int groupId,
    JournalPeriod period,
  ) async {
    gridLoads++;
    gridPeriods.add(period);
    await gridGate?.future;
    final error = getError;
    if (error != null) throw error;
    return monthGrid;
  }

  @override
  Future<void> saveEntry(JournalEntryUpdate update) async {
    final error = saveError;
    if (error != null) throw error;
    savedEntries.add(update);
  }

  @override
  Future<void> saveLesson(int lessonId, JournalLessonUpdate update) async {
    await saveGate?.future;
    final error = saveError;
    if (error != null) throw error;
    saved.add((lessonId, update));
  }

  /// Bodies the offline queue sent.
  final List<(int, Map<String, dynamic>)> savedBodies = [];

  @override
  Future<void> saveLessonBody(int lessonId, Map<String, dynamic> body) async {
    await queueGate?.future;
    final error = saveError;
    if (error != null) throw error;
    if (refusedLessons.contains(lessonId)) {
      throw const ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);
    }
    if (refuseGradeReset &&
        body.containsKey('lessonType') &&
        body['confirmGradeReset'] != true) {
      throw const ApiException(
        kind: ApiErrorKind.unknown,
        statusCode: 409,
        code: gradeResetCode,
      );
    }
    savedBodies.add((lessonId, body));
  }

  @override
  Future<void> setHeld(int lessonId, {required bool isHeld}) async {
    final error = heldError;
    if (error != null) throw error;
    heldCalls.add((lessonId, isHeld));
  }

  @override
  Future<void> createLesson(int groupId, JournalLessonCreate create) async {
    final error = createError;
    if (error != null) throw error;
    created.add((groupId, create));
  }

  @override
  Future<void> cancelLesson(int lessonId, {String? reason}) async {
    cancelled.add((lessonId, reason));
  }

  @override
  Future<void> setHeldBulk(List<int> lessonIds, {required bool isHeld}) async {
    final error = heldError;
    if (error != null) throw error;
    heldBulkCalls.add((List.of(lessonIds), isHeld));
  }

  /// What `exportJournal` was asked: group, from, to.
  final List<(int, DateTime, DateTime)> exportCalls = [];
  Object? exportError;

  @override
  Future<Uint8List> exportJournal(
    int groupId, {
    required DateTime from,
    required DateTime to,
  }) async {
    exportCalls.add((groupId, from, to));
    final error = exportError;
    if (error != null) throw error;
    return Uint8List.fromList([0x50, 0x4B, 0x03, 0x04]);
  }
}

/// Two students with a cell, one without, a lesson long past.
Map<String, dynamic> sampleDayJson({
  bool canEdit = true,
  bool canSetHeld = true,
  int status = 0,
  int lessonType = 0,
  String lessonDate = '2000-01-10',
  List<Map<String, Object?>>? students,
}) => {
  'lessonId': 10,
  'groupName': 'FL-01',
  'lessonDate': lessonDate,
  'dayOfWeek': 1,
  'topic': 'Виджеты',
  'homework': null,
  'lessonType': lessonType,
  'mentorName': 'Али Валиев',
  'status': status,
  'canEdit': canEdit,
  'canSetHeld': canSetHeld,
  'students': students ?? _students,
};

final List<Map<String, Object?>> _students = [
  {
    'studentId': 1,
    'studentName': 'Шарипов Рустам',
    'entryId': 100,
    'attendanceStatus': null,
    'startTime': '14:00:00',
    'endTime': '15:30:00',
  },
  {
    'studentId': 2,
    'studentName': 'Каримова Мадина',
    'entryId': 101,
    'attendanceStatus': 1,
    'startTime': '14:00:00',
    'endTime': '15:30:00',
  },
  {
    'studentId': 3,
    'studentName': 'Назаров Фарход',
    'entryId': null,
    'attendanceStatus': null,
    'startTime': '14:00:00',
    'endTime': '15:30:00',
  },
];

/// The strip item that goes with [sampleDayJson].
JournalLesson sampleLesson({bool canEdit = true, bool canSetHeld = true}) =>
    JournalLesson.fromJson({
      'id': 10,
      'lessonDate': '2000-01-10',
      'dayOfWeek': 1,
      'lessonType': 0,
      'status': 0,
      'canEdit': canEdit,
      'canSetHeld': canSetHeld,
    });

/// A month of two lessons (a regular one, long past, and an exam) and three students.
///
/// Sharipov: present at lesson 10 with 8 + 2 bonus and a comment, nothing at lesson 11.
/// Karimova: absent at lesson 10, nothing at lesson 11. Nazarov has no cells at all.
Map<String, dynamic> sampleMonthJson({
  bool canEdit = true,
  String secondLessonDate = '2000-01-12',
}) => {
  'id': 5,
  'groupName': 'FL-01',
  'year': 2000,
  'month': 1,
  'lessons': [
    {
      'id': 10,
      'lessonDate': '2000-01-10',
      'dayOfWeek': 1,
      'lessonType': 0,
      'status': 1,
      'canEdit': canEdit,
      'canSetHeld': true,
    },
    {
      'id': 11,
      'lessonDate': secondLessonDate,
      'dayOfWeek': 3,
      'lessonType': 1,
      'status': 0,
      'canEdit': canEdit,
      'canSetHeld': true,
    },
  ],
  'progresses': [
    {
      'studentId': 1,
      'studentName': 'Шарипов Рустам',
      'monthlyTotalScores': 10,
      'studentEntries': [
        {
          'id': 100,
          'lessonId': 10,
          'grade': 8,
          'bonusPoints': 2,
          'attendanceStatus': 0,
          'comment': 'Молодец',
          'commentCategory': 1,
          'audit': sampleAuditJson(),
        },
        {'id': 102, 'lessonId': 11, 'grade': 0, 'attendanceStatus': null},
      ],
    },
    {
      'studentId': 2,
      'studentName': 'Каримова Мадина',
      'monthlyTotalScores': 0,
      'studentEntries': [
        {'id': 101, 'lessonId': 10, 'grade': 0, 'attendanceStatus': 1},
        {'id': 103, 'lessonId': 11, 'grade': 0, 'attendanceStatus': null},
      ],
    },
    {
      'studentId': 3,
      'studentName': 'Назаров Фарход',
      'monthlyTotalScores': 0,
      'studentEntries': <Map<String, Object?>>[],
    },
  ],
};

/// [sampleMonthJson] with Karimova gone from the group on 12.11.2026 ("left", `membership: 1`).
Map<String, dynamic> formerMonthJson() {
  final json = sampleMonthJson();
  final rows = json['progresses'] as List<Map<String, Object?>>;
  return {
    ...json,
    'progresses': [
      for (final row in rows)
        row['studentId'] == 2
            ? {...row, 'membership': 1, 'leftDate': '2026-11-12T00:00:00'}
            : row,
    ],
  };
}

/// [grid] with [studentId] marked "present" in lesson 11, where nobody is marked at first.
JournalMonthGrid markedInLesson11(
  JournalMonthGrid grid, {
  required int studentId,
}) => grid.copyWith(
  students: [
    for (final student in grid.students)
      student.studentId == studentId
          ? student.copyWith(
              cells: {
                ...student.cells,
                11: student.cells[11]!.copyWith(
                  attendance: AttendanceStatus.present,
                ),
              },
            )
          : student,
  ],
);

/// The `audit` block of `nizom-docs/api/audit.md`: Ali changed it on 27.10.2026 at 15:25 (Dushanbe).
Map<String, Object?> sampleAuditJson() => {
  'createdAt': '2026-10-27T09:00:00Z',
  'createdBy': {'id': 3, 'name': 'Али Каримов'},
  'createdBySource': 'User',
  'updatedAt': '2026-10-27T10:25:00Z',
  'updatedBy': {'id': 3, 'name': 'Али Каримов'},
  'updatedBySource': 'User',
};
