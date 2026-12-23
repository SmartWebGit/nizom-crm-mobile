import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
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
    this.mentorId,
    this.entries = const {},
    this.saving = false,
    this.queued = false,
  });

  /// `null`: untouched.
  final String? topic;
  final String? homework;

  /// `null`: untouched, or back to the lesson's own type (then nothing is sent).
  final LessonType? lessonType;

  /// The person has already agreed, for this [lessonType], that the grades of the exam are reset:
  /// the server is told so with the save instead of asking the same again.
  final bool gradeResetAgreed;

  /// `null`: untouched, or back to the lesson's own teacher.
  final int? mentorId;

  /// Changed cells by `entryId`.
  final Map<int, JournalEntryEdit> entries;
  final bool saving;

  /// The changes could not reach the server and wait in the phone's queue (offline). Any new edit
  /// makes a draft that is not queued yet, so this is `false` again.
  final bool queued;

  bool get isDirty =>
      topic != null ||
      homework != null ||
      lessonType != null ||
      mentorId != null ||
      entries.values.any((edit) => !edit.isEmpty);

  /// How many things wait to be saved: each changed cell counts once, and so does the topic, the
  /// homework, the lesson type and the teacher. For "4 changes · not saved".
  int get changeCount =>
      (topic != null ? 1 : 0) +
      (homework != null ? 1 : 0) +
      (lessonType != null ? 1 : 0) +
      (mentorId != null ? 1 : 0) +
      entries.values.where((edit) => !edit.isEmpty).length;

  JournalDraft copyWith({
    String? topic,
    String? homework,
    Map<int, JournalEntryEdit>? entries,
    bool? saving,
    bool queued = false,
  }) => JournalDraft(
    topic: topic ?? this.topic,
    homework: homework ?? this.homework,
    lessonType: lessonType,
    gradeResetAgreed: gradeResetAgreed,
    mentorId: mentorId,
    entries: entries ?? this.entries,
    saving: saving ?? this.saving,
    queued: queued,
  );

  /// The draft with the lesson type set to [value]; `null` drops the change and what was agreed to
  /// for it.
  JournalDraft withLessonType(
    LessonType? value, {
    bool gradeResetAgreed = false,
  }) => JournalDraft(
    topic: topic,
    homework: homework,
    lessonType: value,
    gradeResetAgreed: value != null && gradeResetAgreed,
    mentorId: mentorId,
    entries: entries,
    saving: saving,
  );

  /// The draft with the teacher set to [value]; `null` drops the change.
  JournalDraft withMentorId(int? value) => JournalDraft(
    topic: topic,
    homework: homework,
    lessonType: lessonType,
    gradeResetAgreed: gradeResetAgreed,
    mentorId: value,
    entries: entries,
    saving: saving,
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

  JournalLessonUpdate toUpdate({
    bool confirmMentorConflict = false,
    bool confirmGradeReset = false,
  }) => JournalLessonUpdate(
    topic: topic,
    homework: homework,
    lessonType: lessonType,
    confirmGradeReset: confirmGradeReset || gradeResetAgreed,
    mentorId: mentorId,
    confirmMentorConflict: confirmMentorConflict,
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
