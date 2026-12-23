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

  /// Whether the last save waits in the phone for a connection. Safe to ask after the widget that
  /// saved is gone.
  bool get isQueued => !_disposed && state.queued;

  /// The person chose not to save: back to what waits in the queue, or to what the server has.
  void discard() => state = _waiting();

  /// A tap on one of the four attendance keys: that status. The API cannot clear a saved mark
  /// (`null` means "do not change"), so choosing again keeps it.
  void setAttendance(JournalStudentEntry student, AttendanceStatus status) {
    final entryId = student.entryId;
    if (entryId == null) return;
    state = state.withEntry(entryId, JournalEntryEdit(attendance: status));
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
    state = draft;
  }

  /// Result of the cell sheet: grade, bonus and comment. Fields left `null` stay as they were.
  void setEntryDetails(
    int entryId, {
    double? grade,
    double? bonusPoints,
    String? comment,
    CommentCategory? category,
  }) {
    state = state.withEntry(
      entryId,
      JournalEntryEdit(
        grade: grade,
        bonusPoints: bonusPoints,
        comment: comment,
        category: category,
      ),
    );
  }

  void setTopic(String value) => state = state.copyWith(topic: value);

  void setHomework(String value) => state = state.copyWith(homework: value);

  /// The lesson type, as the exam switch sets it. Moving to a scale of another size (0–10 or
  /// 0–100) resets the grades, as on the web: every cell with a grade gets 0 in the draft.
  /// Picking the lesson's own type again drops the change and brings the grades back. The caller has
  /// asked first and named the number of grades, so an exam with grades goes to the server as agreed
  /// to.
  void setLessonType(
    LessonType next, {
    required LessonType original,
    required List<JournalStudentEntry> students,
  }) {
    if (next == original) {
      state = state.withOwnLessonType();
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
    state = draft;
  }

  /// The teacher of the lesson, picked by staff. The original teacher means "no change".
  void setMentor(int mentorId, {required int? original}) =>
      state = state.withMentorId(mentorId == original ? null : mentorId);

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
    final sending = draft.copyWith(saving: true);
    state = sending;
    final outbox = draft.inQueue
        ? ref.read(journalOutboxProvider.notifier)
        : null;
    final update = draft.toUpdate(
      confirmMentorConflict: confirmMentorConflict,
      confirmGradeReset: confirmGradeReset,
    );
    try {
      // Everything queued was taken back: the server has nothing to change.
      if (!update.isEmpty) {
        await ref
            .read(journalRepositoryProvider)
            .saveLesson(arg.lessonId, update);
      }
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.noConnection) {
        if (!_disposed) state = state.copyWith(saving: false);
        rethrow;
      }
      // No connection: the changes wait in the phone and go to the server by themselves (offline
      // queue). The draft stays on screen, marked as queued.
      final kept = await ref
          .read(journalOutboxProvider.notifier)
          .enqueue(
            groupId: arg.groupId,
            lessonId: arg.lessonId,
            body: update.toJson(),
            replaces: draft.inQueue,
          );
      if (!kept) {
        if (!_disposed) state = state.copyWith(saving: false);
        rethrow;
      }
      if (!_disposed) {
        state = state.copyWith(
          saving: false,
          queued: identical(state, sending),
          inQueue: true,
        );
      }
      return true;
    } on Object {
      if (!_disposed) state = state.copyWith(saving: false);
      rethrow;
    }
    // The queue has an older version of these changes: sent later, it would undo them.
    await outbox?.remove(arg.lessonId);
    if (!_disposed) await _reloadAndClear(sending);
    return true;
  }

  /// What waited in the queue has reached the server. Edits made since then stay.
  Future<void> queueSent() => _reloadAndClear(state.queued ? state : null);

  /// The server refused what waited, and the queue let it go: the changes are only on this screen
  /// now, not saved.
  void queueRefused() => state = state.copyWith(inQueue: false);

  /// The server has [sent]. The lesson is reloaded before the draft is dropped, so the rows never
  /// flash their old values. A draft that has become something else since then stays: its edits are
  /// not saved yet.
  Future<void> _reloadAndClear(JournalDraft? sent) async {
    try {
      final _ = await ref.refresh(journalDayProvider(arg).future);
    } on Object {
      // Saved. A failed reload is shown by the day itself, with a retry.
    }
    if (_disposed) return;
    ref.invalidate(journalLessonsProvider);
    state = identical(state, sent)
        ? const JournalDraft()
        : state.copyWith(saving: sent == null && state.saving, inQueue: false);
  }
}
