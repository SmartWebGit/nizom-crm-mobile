import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';

/// What the mentor changed in one student's cell and has not saved yet. A `null` field is
/// "untouched": it keeps the value from the server.
class JournalEntryEdit {
  const JournalEntryEdit({
    this.attendance,
    this.grade,
    this.bonusPoints,
    this.comment,
    this.category,
  });

  final AttendanceStatus? attendance;
  final double? grade;
  final double? bonusPoints;
  final String? comment;
  final CommentCategory? category;

  bool get isEmpty =>
      attendance == null &&
      grade == null &&
      bonusPoints == null &&
      comment == null &&
      category == null;

  /// This edit with [grade] in place of its own; `null`: the grade is untouched.
  JournalEntryEdit withGrade(double? grade) => JournalEntryEdit(
    attendance: attendance,
    grade: grade,
    bonusPoints: bonusPoints,
    comment: comment,
    category: category,
  );

  /// This edit with [other] on top: its fields win where it has them.
  JournalEntryEdit merge(JournalEntryEdit other) => JournalEntryEdit(
    attendance: other.attendance ?? attendance,
    grade: other.grade ?? grade,
    bonusPoints: other.bonusPoints ?? bonusPoints,
    comment: other.comment ?? comment,
    category: other.category ?? category,
  );
}

/// Unsaved changes of one lesson's day screen. Held apart from the server data, so a failed save
/// loses nothing and "is there anything to save" is a plain question to this object.
class JournalDraft {
  const JournalDraft({
    this.topic,
    this.homework,
    this.lessonType,
    this.gradeResetAgreed = false,
    this.ownGrades = const {},
    this.mentorId,
    this.mentorConflictAgreed = false,
    this.entries = const {},
    this.saving = false,
    this.queued = false,
    this.inQueue = false,
  });

  /// The changes that wait in the phone's queue, as they were typed: [body] is what [toUpdate] made
  /// of them (`QueuedLesson.body`).
  factory JournalDraft.fromQueue(Map<String, dynamic> body) => JournalDraft(
    topic: body['topic'] as String?,
    homework: body['homework'] as String?,
    lessonType: body['lessonType'] == null
        ? null
        : LessonType.fromValue(body['lessonType']),
    gradeResetAgreed: body['confirmGradeReset'] == true,
    mentorId: looseInt(body['mentorId']),
    mentorConflictAgreed: body['confirmMentorConflict'] == true,
    entries: {
      for (final cell in (body['entries'] as List? ?? const []))
        if (cell case {'entryId': final num id})
          id.toInt(): JournalEntryEdit(
            attendance: AttendanceStatus.fromValue(cell['attendanceStatus']),
            grade: looseNum(cell['grade'])?.toDouble(),
            bonusPoints: looseNum(cell['bonusPoints'])?.toDouble(),
            comment: cell['comment'] as String?,
            category: CommentCategory.fromValue(cell['commentCategory']),
          ),
    },
    queued: true,
    inQueue: true,
  );

  /// `null`: untouched.
  final String? topic;
  final String? homework;

  /// `null`: untouched, or the lesson's own type again (see [_mayBeSent]).
  final LessonType? lessonType;

  /// The person has already agreed, for this [lessonType], that the grades of the exam are reset:
  /// the server is told so with the save instead of asking the same again.
  final bool gradeResetAgreed;

  /// The grades typed on the lesson's own scale before [lessonType] was changed, by `entryId`: they
  /// come back together with the own type.
  final Map<int, double> ownGrades;

  /// `null`: untouched, or the lesson's own teacher again (see [_mayBeSent]).
  final int? mentorId;

  /// The person has already agreed that [mentorId] teaches another group at that time.
  final bool mentorConflictAgreed;

  /// Changed cells by `entryId`.
  final Map<int, JournalEntryEdit> entries;
  final bool saving;

  /// The changes could not reach the server and wait in the phone's queue (offline). Any new edit
  /// makes a draft that is not queued yet, so this is `false` again.
  final bool queued;

  /// The queue has this lesson, maybe as it was before the last edits. Everything that waits is in
  /// the draft too, so the next save takes its place.
  final bool inQueue;

  /// Something here is neither on the server nor in the queue.
  bool get isDirty => !queued && changeCount > 0;

  /// A version of these changes is on its way or waits in the queue: the server may have it before
  /// anything typed now. The lesson's own type or teacher is then a change like any other and is
  /// sent by name. Dropped as "no change", it would leave the lesson with the taken back one.
  bool get _mayBeSent => saving || inQueue;

  /// How many things wait to be saved: each changed cell counts once, and so does the topic, the
  /// homework, the lesson type and the teacher. For "4 changes · not saved".
  int get changeCount =>
      (topic != null ? 1 : 0) +
      (homework != null ? 1 : 0) +
      (lessonType != null ? 1 : 0) +
      (mentorId != null ? 1 : 0) +
      entries.values.where((edit) => !edit.isEmpty).length;

  /// [type] and [mentor] are records, because their value may be `null`: back to the lesson's own.
  JournalDraft copyWith({
    String? topic,
    String? homework,
    ({LessonType? value, bool gradeResetAgreed})? type,
    ({int? id, bool conflictAgreed})? mentor,
    Map<int, double>? ownGrades,
    Map<int, JournalEntryEdit>? entries,
    bool? saving,
    bool? inQueue,
    bool queued = false,
  }) => JournalDraft(
    topic: topic ?? this.topic,
    homework: homework ?? this.homework,
    lessonType: type == null ? lessonType : type.value,
    gradeResetAgreed: type == null ? gradeResetAgreed : type.gradeResetAgreed,
    mentorId: mentor == null ? mentorId : mentor.id,
    mentorConflictAgreed: mentor == null
        ? mentorConflictAgreed
        : mentor.conflictAgreed,
    ownGrades: ownGrades ?? this.ownGrades,
    entries: entries ?? this.entries,
    saving: saving ?? this.saving,
    inQueue: inQueue ?? this.inQueue,
    queued: queued,
  );

  /// The draft with the lesson type changed to [value], off the lesson's own scale: the grades typed
  /// on it are remembered for the way back.
  JournalDraft withLessonType(
    LessonType value, {
    bool gradeResetAgreed = false,
  }) => copyWith(
    type: (value: value, gradeResetAgreed: gradeResetAgreed),
    ownGrades: {
      for (final entry in entries.entries) entry.key: ?entry.value.grade,
    },
  );

  /// The lesson's [own] type again, and the grades are what they were before the change: the typed
  /// ones, or what [students] have. Sent by name ([_mayBeSent]) they are all sent, so the reset the
  /// server asks about loses nothing.
  JournalDraft withOwnLessonType(
    LessonType own,
    List<JournalStudentEntry> students,
  ) {
    if (lessonType == null) return this;
    final byName = _mayBeSent;
    final saved = {
      if (byName)
        for (final student in students) student.entryId: student.grade ?? 0,
    };
    return copyWith(
      type: (value: byName ? own : null, gradeResetAgreed: byName),
      ownGrades: const {},
      entries: {
        for (final MapEntry(key: id, value: edit) in entries.entries)
          id: edit.withGrade(
            ownGrades[id] ?? (edit.grade == null ? null : saved[id]),
          ),
      },
    );
  }

  /// The draft with the teacher set to [value]; the lesson's [own] one is no change ([_mayBeSent]).
  JournalDraft withMentor(int value, {required int? own}) => copyWith(
    mentor: (
      id: value == own && !_mayBeSent ? null : value,
      conflictAgreed: value == mentorId && mentorConflictAgreed,
    ),
  );

  /// The changes on their way to the server. What the person has agreed to stays with them: without
  /// a connection they end up in the queue, and there is nobody to ask again when it is sent.
  JournalDraft sending({
    bool confirmMentorConflict = false,
    bool confirmGradeReset = false,
  }) => copyWith(
    saving: true,
    type: (
      value: lessonType,
      gradeResetAgreed: gradeResetAgreed || confirmGradeReset,
    ),
    mentor: (
      id: mentorId,
      conflictAgreed: mentorConflictAgreed || confirmMentorConflict,
    ),
  );

  /// Adds [change] to what is already changed in the cell [entryId].
  JournalDraft withEntry(int entryId, JournalEntryEdit change) {
    final current = entries[entryId];
    return copyWith(
      entries: {
        ...entries,
        entryId: current == null ? change : current.merge(change),
      },
    );
  }

  JournalEntryEdit? _editOf(JournalStudentEntry student) {
    final id = student.entryId;
    return id == null ? null : entries[id];
  }

  /// What the screen shows: the unsaved value if there is one, else the saved one.
  AttendanceStatus? attendanceOf(JournalStudentEntry student) =>
      _editOf(student)?.attendance ?? student.attendance;

  double? gradeOf(JournalStudentEntry student) =>
      _editOf(student)?.grade ?? student.grade;

  double? bonusOf(JournalStudentEntry student) =>
      _editOf(student)?.bonusPoints ?? student.bonusPoints;

  String? commentOf(JournalStudentEntry student) =>
      _editOf(student)?.comment ?? student.comment;

  CommentCategory? categoryOf(JournalStudentEntry student) =>
      _editOf(student)?.category ?? student.category;

  /// How many of [students] have a grade, saved or unsaved: a change of scale resets them.
  int gradedCount(List<JournalStudentEntry> students) =>
      students.where((student) => (gradeOf(student) ?? 0) > 0).length;

  JournalLessonUpdate toUpdate() => JournalLessonUpdate(
    topic: topic,
    homework: homework,
    lessonType: lessonType,
    confirmGradeReset: gradeResetAgreed,
    mentorId: mentorId,
    confirmMentorConflict: mentorConflictAgreed,
    entries: [
      for (final entry in entries.entries)
        if (!entry.value.isEmpty)
          JournalEntryUpdate(
            entryId: entry.key,
            grade: entry.value.grade,
            bonusPoints: entry.value.bonusPoints,
            attendance: entry.value.attendance,
            comment: entry.value.comment,
            category: entry.value.category,
          ),
    ],
  );
}
