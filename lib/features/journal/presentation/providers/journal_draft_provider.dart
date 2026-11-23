import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';

import 'journal_day_provider.dart';
import 'journal_lessons_provider.dart';

/// The unsaved changes of one lesson. Lives while the lesson is on screen; leaving it drops the
/// draft (the screen asks first, see `confirmDiscardJournalChanges`).
final journalDraftProvider = NotifierProvider.autoDispose
    .family<JournalDraftNotifier, JournalDraft, JournalLessonKey>(
      JournalDraftNotifier.new,
    );

class JournalDraftNotifier
    extends AutoDisposeFamilyNotifier<JournalDraft, JournalLessonKey> {
  bool _disposed = false;

  @override
  JournalDraft build(JournalLessonKey arg) {
    // An invalidated provider builds again on the same notifier, so the flag is reset here.
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return const JournalDraft();
  }

  /// Tap on the attendance chip: next status in the cycle (`AttendanceStatus.next`).
  void cycleAttendance(JournalStudentEntry student) {
    final entryId = student.entryId;
    if (entryId == null) return;
    final next = AttendanceStatus.next(state.attendanceOf(student));
    state = state.withEntry(entryId, JournalEntryEdit(attendance: next));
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

  /// Sends the draft. Throws `ApiException` and keeps the draft when the server refuses, so
  /// nothing the mentor typed is lost. On success the lesson is reloaded and the draft cleared.
  Future<void> save() async {
    final draft = state;
    if (draft.saving || !draft.isDirty) return;
    state = draft.copyWith(saving: true);
    try {
      await ref
          .read(journalRepositoryProvider)
          .saveLesson(arg.lessonId, draft.toUpdate());
    } on Object {
      if (!_disposed) state = state.copyWith(saving: false);
      rethrow;
    }
    if (_disposed) return;

    // Reload before dropping the draft, so the rows never flash their old values.
    try {
      final _ = await ref.refresh(journalDayProvider(arg).future);
    } on Object {
      // Saved. A failed reload is shown by the day itself, with a retry.
    }
    if (_disposed) return;
    ref.invalidate(journalLessonsProvider);
    state = const JournalDraft();
  }
}
