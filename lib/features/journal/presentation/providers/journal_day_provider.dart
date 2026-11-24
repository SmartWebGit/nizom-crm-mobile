import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';

import 'journal_grid_provider.dart';
import 'journal_lessons_provider.dart';

/// One lesson of one group.
typedef JournalLessonKey = ({int groupId, int lessonId});

/// A lesson with its students (`GET /api/Journal/{groupId}/lesson`).
final journalDayProvider = FutureProvider.autoDispose
    .family<JournalDay, JournalLessonKey>(
      (ref, key) =>
          ref.watch(journalRepositoryProvider).getDay(key.groupId, key.lessonId),
    );

/// Actions on a lesson that are not part of the draft.
final journalActionsProvider = Provider<JournalActions>(JournalActions.new);

class JournalActions {
  JournalActions(this._ref);

  final Ref _ref;

  /// Marks the lesson as held by hand, or takes the mark off. Throws `ApiException`; the screen
  /// shows it. Reloads the lesson first, so the badge changes only once the server has agreed.
  Future<void> setHeld(JournalLessonKey key, {required bool isHeld}) async {
    await _ref
        .read(journalRepositoryProvider)
        .setHeld(key.lessonId, isHeld: isHeld);
    try {
      final _ = await _ref.refresh(journalDayProvider(key).future);
    } on Object {
      // The mark is saved; a failed reload is shown by the day itself, with a retry.
    }
    _ref.invalidate(journalLessonsProvider);
  }

  /// Saves one cell of the month table at once. Throws `ApiException`; the sheet shows it and
  /// stays open. Marking attendance may make the server count the lesson as held, and a loaded day
  /// is now old, so both are reloaded; the table is reloaded first, so it never shows the old value.
  Future<void> saveEntry(JournalMonthKey month, JournalEntryUpdate update) async {
    await _ref.read(journalRepositoryProvider).saveEntry(update);
    _ref
      ..invalidate(journalDayProvider)
      ..invalidate(journalLessonsProvider);
    try {
      final _ = await _ref.refresh(journalGridProvider(month).future);
    } on Object {
      // The cell is saved; a failed reload is shown by the table, with a retry.
    }
  }
}
