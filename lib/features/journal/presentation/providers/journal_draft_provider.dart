import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';

/// The unsaved changes of one lesson. Lives while the lesson is on screen. Leaving drops the draft
/// once the person agrees (`confirmDiscardJournalChanges`). What waits in the phone's queue is
/// there again when the lesson is opened the next time.
final journalDraftProvider = NotifierProvider.autoDispose
    .family<JournalDraftNotifier, JournalDraft, JournalLessonKey>(
      JournalDraftNotifier.new,
    );

class JournalDraftNotifier extends Notifier<JournalDraft> {
  JournalDraftNotifier(this.arg);

  final JournalLessonKey arg;
  bool _disposed = false;

  /// Counts what the person typed: a save tells by it whether anything has changed while it was on
  /// its way.
  int _edits = 0;

  void _edit(JournalDraft next) {
    if (identical(next, state)) return;
    _edits++;
    state = next;
  }

  @override
  JournalDraft build() {
    // An invalidated provider builds again on the same notifier, so the flag is reset here.
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return _waiting();
  }

  /// The changes of this lesson that wait in the phone's queue, else none. The app shell keeps the
  /// queue alive.
  JournalDraft _waiting() {
    if (!ref.read(journalOutboxProvider.exists)) return const JournalDraft();
    final waiting = ref
        .read(journalOutboxProvider.notifier)
        .waitingFor(arg.lessonId);
    return waiting == null
        ? const JournalDraft()
        : JournalDraft.fromQueue(waiting.body);
  }

  bool _savedLater = false;

  /// Whether the last save waits in the phone for a connection. Safe to ask after the widget that
  /// saved is gone.
  bool get isQueued => _savedLater;

  JournalOutbox get _outbox => ref.read(journalOutboxProvider.notifier);

  /// The person chose not to save: back to what waits in the queue, or to what the server has. A
  /// save on its way cannot be called back, so its draft stays until it is answered.
  void discard() {
    if (!state.saving) state = _waiting();
  }

  /// A tap on one of the four attendance keys: that status. The API cannot clear a saved mark
  /// (`null` means "do not change"), so choosing again keeps it.
  void setAttendance(JournalStudentEntry student, AttendanceStatus status) {
    final entryId = student.entryId;
    if (entryId == null) return;
    _edit(state.withEntry(entryId, JournalEntryEdit(attendance: status)));
  }

  /// "All present": marks everyone who has no mark yet. Marks already set are kept.
  void markUnmarkedPresent(List<JournalStudentEntry> students) {
    var draft = state;
    for (final student in students) {
      final entryId = student.entryId;
      if (entryId == null || draft.attendanceOf(student) != null) continue;
      draft = draft.withEntry(
        entryId,
        const JournalEntryEdit(attendance: AttendanceStatus.present),
      );
    }
    _edit(draft);
  }

  /// Result of the cell sheet: grade, bonus and comment. Fields left `null` stay as they were.
  void setEntryDetails(
    int entryId, {
    double? grade,
    double? bonusPoints,
    String? comment,
    CommentCategory? category,
  }) {
    _edit(
      state.withEntry(
        entryId,
        JournalEntryEdit(
          grade: grade,
          bonusPoints: bonusPoints,
          comment: comment,
          category: category,
        ),
      ),
    );
  }

  void setTopic(String value) => _edit(state.copyWith(topic: value));

  void setHomework(String value) => _edit(state.copyWith(homework: value));

  /// The lesson type, as the exam switch sets it. Moving to a scale of another size (0–10 or
  /// 0–100) resets the grades, as on the web: every cell with a grade gets 0 in the draft.
  /// The lesson's own scale again means its own type (a test or a practice is not turned into a
  /// regular lesson) and brings the grades back. The caller has asked first and named the number of
  /// grades, so an exam with grades goes to the server as agreed to.
  void setLessonType(
    LessonType next, {
    required LessonType original,
    required List<JournalStudentEntry> students,
  }) {
    if (next.maxGrade == original.maxGrade) {
      _edit(state.withOwnLessonType(original, students));
      return;
    }
    final previous = state.lessonType ?? original;
    var draft = state.withLessonType(
      next,
      gradeResetAgreed:
          previous == LessonType.exam && state.gradedCount(students) > 0,
    );
    if (next.maxGrade != previous.maxGrade) {
      for (final student in students) {
        final entryId = student.entryId;
        if (entryId == null) continue;
        final grade = draft.gradeOf(student);
        if (grade == null || grade == 0) continue;
        draft = draft.withEntry(entryId, const JournalEntryEdit(grade: 0));
      }
    }
    _edit(draft);
  }

  /// The teacher of the lesson, picked by staff.
  void setMentor(int mentorId, {required int? original}) =>
      _edit(state.withMentor(mentorId, own: original));

  /// Sends the draft. Returns `false` when there was nothing to send. Throws `ApiException` and
  /// keeps the draft when the server refuses, so nothing the mentor typed is lost; a clash of the
  /// new teacher (409 `MENTOR_TIME_CONFLICT`) and grades that would be reset (409
  /// `LESSON_GRADES_RESET`) come back the same way, and the caller asks the user and calls again
  /// with [confirmMentorConflict] or [confirmGradeReset]. On success the lesson is reloaded and the
  /// draft cleared; what was typed meanwhile stays.
  Future<bool> save({
    bool confirmMentorConflict = false,
    bool confirmGradeReset = false,
  }) async {
    final draft = state;
    if (draft.saving || !draft.isDirty) return false;
    final sending = draft.sending(
      confirmMentorConflict: confirmMentorConflict,
      confirmGradeReset: confirmGradeReset,
    );
    state = sending;
    final edits = _edits;
    // Leaving the lesson does not stop the save: without a connection it has to reach the queue.
    final alive = ref.keepAlive();
    try {
      _savedLater = !await _send(sending);
      if (!_savedLater) await _reloadDay();
      final untouched = _edits == edits;
      if (!_disposed) {
        state = untouched && !_savedLater
            ? const JournalDraft()
            : state.copyWith(
                saving: false,
                queued: untouched,
                inQueue: _savedLater,
              );
      }
      return true;
    } on Object {
      if (!_disposed) state = state.copyWith(saving: false);
      rethrow;
    } finally {
      alive.close();
    }
  }

  /// `true`: the server has the changes. `false`: there is no connection, they wait in the phone and
  /// go to the server by themselves (offline queue).
  Future<bool> _send(JournalDraft sending) async {
    final repository = ref.read(journalRepositoryProvider);
    final update = sending.toUpdate();
    try {
      // The queue may be sending an older version right now: this one has to come after it.
      if (sending.inQueue) await _outbox.idle;
      await repository.saveLesson(arg.lessonId, update);
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.noConnection) rethrow;
      final kept = await _outbox.enqueue(
        groupId: arg.groupId,
        lessonId: arg.lessonId,
        body: update.toJson(),
        replaces: sending.inQueue,
      );
      if (!kept) rethrow;
      return false;
    }
    // The queue has an older version of these changes: sent later, it would undo them.
    if (sending.inQueue) await _outbox.remove(arg.lessonId);
    return true;
  }

  /// What waited in the queue has reached the server. Edits made since then stay, and a save of
  /// them that is on its way goes on.
  Future<void> queueSent() async {
    final edits = state.queued ? _edits : null;
    await _reloadDay();
    if (_disposed) return;
    state = _edits == edits
        ? const JournalDraft()
        : state.copyWith(inQueue: false);
  }

  /// The server refused what waited, and the queue let it go: the changes are only on this screen
  /// now, not saved.
  void queueRefused() => state = state.copyWith(inQueue: false);

  /// Reads the saved lesson again before the draft is dropped, so the rows never flash their old
  /// values.
  Future<void> _reloadDay() async {
    if (_disposed) return;
    try {
      final _ = await ref.refresh(journalDayProvider(arg).future);
    } on Object {
      // Saved. A failed reload is shown by the day itself, with a retry.
    }
    if (!_disposed) ref.invalidate(journalLessonsProvider);
  }
}
