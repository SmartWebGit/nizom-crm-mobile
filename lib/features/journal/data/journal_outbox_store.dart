import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:shared_preferences/shared_preferences.dart';

final journalOutboxStoreProvider = Provider<JournalOutboxStore>(
  (ref) => JournalOutboxStore(
    ref.watch(appDatabaseProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/// The queue of unsent journal saves, kept in the phone's database (drift; marks and grades are not
/// secrets, tokens never go here). One row per lesson and user.
///
/// Builds before this one kept the queue in SharedPreferences: the first [load] moves it into the
/// database, in one transaction, and only then removes the old key, so a crash midway loses nothing.
class JournalOutboxStore {
  JournalOutboxStore(this._database, this._prefs);

  /// Where the queue lived before the database.
  static const legacyKey = 'journal_outbox_v1';

  final AppDatabase _database;
  final SharedPreferences _prefs;

  Future<List<QueuedLesson>> load() async {
    await _moveLegacyQueue();
    final rows = await (_database.select(
      _database.queuedLessons,
    )..orderBy([(row) => OrderingTerm.asc(row.queuedAt)])).get();
    return [for (final row in rows) ?_fromRow(row)];
  }

  /// Replaces the whole queue with [items].
  Future<void> save(List<QueuedLesson> items) =>
      _database.transaction(() async {
        await _database.delete(_database.queuedLessons).go();
        await _insert(items);
      });

  /// Inserts or updates one queued lesson row without wiping unrelated rows or other accounts.
  Future<void> upsert(QueuedLesson item) => _database
      .into(_database.queuedLessons)
      .insert(
        QueuedLessonsCompanion.insert(
          userId: item.userId,
          lessonId: item.lessonId,
          groupId: item.groupId,
          body: jsonEncode(item.body),
          queuedAt: item.queuedAt,
        ),
        mode: InsertMode.insertOrReplace,
      );

  /// Removes specific lessons of [userId] without touching any other rows.
  Future<void> removeForUser(String userId, Iterable<int> lessonIds) async {
    final ids = lessonIds.toSet();
    if (ids.isEmpty) return;
    await (_database.delete(
      _database.queuedLessons,
    )..where((row) => row.userId.equals(userId) & row.lessonId.isIn(ids))).go();
  }

  Future<void> _moveLegacyQueue() async {
    final raw = _prefs.getString(legacyKey);
    if (raw == null) return;
    final legacy = _decodeLegacy(raw);
    await _database.transaction(() => _insert(legacy));
    await _prefs.remove(legacyKey);
  }

  Future<void> _insert(List<QueuedLesson> items) => _database.batch(
    (batch) => batch.insertAll(_database.queuedLessons, [
      for (final item in items)
        QueuedLessonsCompanion.insert(
          userId: item.userId,
          lessonId: item.lessonId,
          groupId: item.groupId,
          body: jsonEncode(item.body),
          queuedAt: item.queuedAt,
        ),
    ], mode: InsertMode.insertOrReplace),
  );

  /// The old JSON list. A broken value must not block the journal: nothing is moved then.
  static List<QueuedLesson> _decodeLegacy(String raw) {
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          QueuedLesson.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  /// A row whose body is not a JSON object is skipped, not thrown: one bad row must not block the
  /// rest of the queue.
  static QueuedLesson? _fromRow(QueuedLessonRow row) {
    final Object? body;
    try {
      body = jsonDecode(row.body);
    } on FormatException {
      return null;
    }
    if (body is! Map) return null;
    return QueuedLesson(
      userId: row.userId,
      groupId: row.groupId,
      lessonId: row.lessonId,
      body: Map<String, dynamic>.from(body),
      queuedAt: row.queuedAt,
    );
  }
}
