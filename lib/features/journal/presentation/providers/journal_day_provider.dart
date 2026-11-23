import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';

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
}
