import 'dart:async';

import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';

/// A journal repository that answers from memory and remembers what it was asked.
/// A lesson date in the year 2000 is always "already started", whatever today is.
class FakeJournalRepository implements JournalRepository {
  FakeJournalRepository({
    List<JournalMonth>? months,
    List<JournalLesson>? lessons,
    JournalDay? day,
  }) : months = months ?? const [JournalMonth(2000, 1)],
       lessons = lessons ?? const [],
       day = day ?? JournalDay.fromJson(sampleDayJson());

  List<JournalMonth> months;
  List<JournalLesson> lessons;
  JournalDay day;

  /// Set to make the next calls fail; `null` to let them pass.
  Object? getError;
  Object? saveError;
  Object? heldError;

  /// When set, `getMonths` waits for it (a slow network).
  Completer<void>? monthsGate;

  int monthsLoads = 0;
  int dayLoads = 0;
  final List<(int, JournalLessonUpdate)> saved = [];
  final List<(int, bool)> heldCalls = [];

  @override
  Future<List<JournalMonth>> getMonths(int groupId) async {
    monthsLoads++;
    await monthsGate?.future;
    final error = getError;
    if (error != null) throw error;
    return months;
  }

  @override
  Future<List<JournalLesson>> getLessons(
    int groupId, {
    required int year,
    required int month,
  }) async {
    final error = getError;
    if (error != null) throw error;
    return lessons;
  }

  @override
  Future<JournalDay> getDay(int groupId, int lessonId) async {
    dayLoads++;
    final error = getError;
    if (error != null) throw error;
    return day;
  }

  @override
  Future<void> saveLesson(int lessonId, JournalLessonUpdate update) async {
    final error = saveError;
    if (error != null) throw error;
    saved.add((lessonId, update));
  }

  @override
  Future<void> setHeld(int lessonId, {required bool isHeld}) async {
    final error = heldError;
    if (error != null) throw error;
    heldCalls.add((lessonId, isHeld));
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
