import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_database.dart';

QueuedLesson _queued({
  String userId = '7',
  int lessonId = 10,
  int minute = 0,
}) => QueuedLesson(
  userId: userId,
  groupId: 1,
  lessonId: lessonId,
  body: {
    'topic': 'Topic $lessonId',
    'entries': [
      {'entryId': 100, 'attendanceStatus': 0},
    ],
  },
  queuedAt: DateTime(2026, 11, 26, 9, minute),
);

/// A store over a fresh database, with [legacy] as the SharedPreferences value of older builds.
Future<(JournalOutboxStore, AppDatabase, SharedPreferences)> _store({
  String? legacy,
}) async {
  SharedPreferences.setMockInitialValues({
    JournalOutboxStore.legacyKey: ?legacy,
  });
  final prefs = await SharedPreferences.getInstance();
  final database = memoryDatabase();
  return (JournalOutboxStore(database, prefs), database, prefs);
}

void main() {
  test('saves and reads the queue back, oldest first', () async {
    final (store, _, _) = await _store();
    final newer = _queued(lessonId: 11, minute: 5);
    final older = _queued();

    await store.save([newer, older]);
    final loaded = await store.load();

    expect([for (final item in loaded) item.lessonId], [10, 11]);
    expect(loaded.first.body, older.body);
    expect(loaded.first.queuedAt, older.queuedAt);
    expect(loaded.first.userId, '7');
    expect(loaded.first.groupId, 1);
  });

  test('save replaces the whole queue', () async {
    final (store, _, _) = await _store();
    await store.save([_queued(), _queued(lessonId: 11)]);
    await store.save([_queued(lessonId: 12)]);

    expect([for (final item in await store.load()) item.lessonId], [12]);
  });

  group('moving the queue of older builds', () {
    test('the SharedPreferences queue moves into the database once', () async {
      final legacy = [_queued(), _queued(userId: '8', lessonId: 20)];
      final (store, _, prefs) = await _store(
        legacy: jsonEncode([for (final item in legacy) item.toJson()]),
      );

      final loaded = await store.load();

      expect(
        [for (final item in loaded) (item.userId, item.lessonId)],
        [('7', 10), ('8', 20)],
      );
      expect(loaded.first.body, legacy.first.body);
      expect(prefs.getString(JournalOutboxStore.legacyKey), isNull);
      // A second read finds the rows once, not twice.
      expect(await store.load(), hasLength(2));
    });

    test(
      'a broken old value is dropped and does not block the journal',
      () async {
        final (store, _, prefs) = await _store(legacy: '{not json');

        expect(await store.load(), isEmpty);
        expect(prefs.getString(JournalOutboxStore.legacyKey), isNull);
      },
    );

    test(
      'a lesson already in the database is not duplicated by the move',
      () async {
        final (store, _, prefs) = await _store();
        await store.save([_queued()]);
        await prefs.setString(
          JournalOutboxStore.legacyKey,
          jsonEncode([_queued().toJson()]),
        );

        expect(await store.load(), hasLength(1));
      },
    );
  });

  test('a row with a broken body is skipped, the rest is read', () async {
    final (store, database, _) = await _store();
    await store.save([_queued()]);
    await database
        .into(database.queuedLessons)
        .insert(
          QueuedLessonsCompanion.insert(
            userId: '7',
            lessonId: 11,
            groupId: 1,
            body: 'not json',
            queuedAt: DateTime(2026, 11, 26, 10),
          ),
        );

    expect([for (final item in await store.load()) item.lessonId], [10]);
  });

  test(
    'the user and lesson are the key: one row per lesson and user',
    () async {
      final (_, database, _) = await _store();
      final row = QueuedLessonsCompanion.insert(
        userId: '7',
        lessonId: 10,
        groupId: 1,
        body: '{}',
        queuedAt: DateTime(2026, 11, 26),
      );
      await database.into(database.queuedLessons).insert(row);

      await expectLater(
        database.into(database.queuedLessons).insert(row),
        throwsA(isA<Exception>()),
      );
      await database
          .into(database.queuedLessons)
          .insert(row, mode: InsertMode.insertOrReplace);
      expect(await database.select(database.queuedLessons).get(), hasLength(1));
    },
  );
}
