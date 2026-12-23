import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_create.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';

import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_grid_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_months_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/unmarked/presentation/providers/unmarked_providers.dart';

/// One lesson of one group.
typedef JournalLessonKey = ({int groupId, int lessonId});

/// A lesson with its students (`GET /api/Journal/{groupId}/lesson`).
final journalDayProvider = FutureProvider.autoDispose
    .family<JournalDay, JournalLessonKey>(
      (ref, key) => ref
          .watch(journalRepositoryProvider)
          .getDay(key.groupId, key.lessonId),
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
    _ref
      ..invalidate(journalLessonsProvider)
      ..invalidate(unmarkedCountProvider);
  }

  /// Adds a lesson on a date outside the schedule (`POST`). Returns `true` once it is saved; the
  /// lessons and the months are reloaded, so the caller can open the new lesson by its date (see
  /// `lessonOnDate`). Throws `ApiException`, including the 409 that asks for a confirmation.
  Future<bool> createLesson(int groupId, JournalLessonCreate create) async {
    await _ref.read(journalRepositoryProvider).createLesson(groupId, create);
    _ref
      ..invalidate(journalMonthsProvider(groupId))
      ..invalidate(journalBlocksProvider(groupId))
      ..invalidate(journalLessonsProvider)
      ..invalidate(journalGridProvider)
      ..invalidate(unmarkedCountProvider);
    return true;
  }

  /// Cancels a lesson: the lesson and all its cells go. A past lesson needs [reason] (Manager and
  /// SuperAdmin only). The screen moves to the default lesson, because the strip no longer has
  /// this one. Throws `ApiException`.
  Future<void> cancelLesson(JournalLessonKey key, {String? reason}) async {
    await _ref
        .read(journalRepositoryProvider)
        .cancelLesson(key.lessonId, reason: reason);
    _ref
      ..invalidate(journalMonthsProvider(key.groupId))
      ..invalidate(journalBlocksProvider(key.groupId))
      ..invalidate(journalLessonsProvider)
      ..invalidate(journalGridProvider)
      ..invalidate(unmarkedCountProvider);
  }

  /// Marks the lessons of the month as held, all at once (up to 200). Throws `ApiException`, and
  /// nothing is marked when the server refuses one of them.
  Future<void> markHeldBulk(List<int> lessonIds) async {
    await _ref
        .read(journalRepositoryProvider)
        .setHeldBulk(lessonIds, isHeld: true);
    _ref
      ..invalidate(journalLessonsProvider)
      ..invalidate(journalGridProvider)
      ..invalidate(journalDayProvider)
      ..invalidate(unmarkedCountProvider);
  }

  /// Saves one cell of the month table at once. Throws `ApiException`; the sheet shows it and
  /// stays open. Marking attendance may make the server count the lesson as held, and a loaded day
  /// is now old, so both are reloaded; the table is reloaded first, so it never shows the old value.
  Future<void> saveEntry(
    JournalPeriodKey period,
    JournalEntryUpdate update,
  ) async {
    await _ref.read(journalRepositoryProvider).saveEntry(update);
    _ref
      ..invalidate(journalDayProvider)
      ..invalidate(journalLessonsProvider)
      ..invalidate(unmarkedCountProvider);
    try {
      final _ = await _ref.refresh(journalGridProvider(period).future);
    } on Object {
      // The cell is saved; a failed reload is shown by the table, with a retry.
    }
  }

  /// The journal of [groupId] from [from] to [to] as an Excel file (`POST /Export/journal`).
  /// Throws `ApiException`; a period without lessons is `notFound`.
  Future<Uint8List> exportJournal(
    int groupId, {
    required DateTime from,
    required DateTime to,
  }) => _ref
      .read(journalRepositoryProvider)
      .exportJournal(groupId, from: from, to: to);
}
