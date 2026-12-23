import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_database.dart';
import '../../support/record_sounds.dart';
import 'support/fake_journal_repository.dart';

const _noConnection = ApiException(kind: ApiErrorKind.noConnection);
const _forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);
const _mentor = AuthUser(id: '7', fullName: 'Ментор', role: Role.mentor);

QueuedLesson _queued({
  String userId = '7',
  int lessonId = 10,
  Map<String, dynamic> body = const {},
}) => QueuedLesson(
  userId: userId,
  groupId: 1,
  lessonId: lessonId,
  body: body,
  queuedAt: DateTime(2026, 11, 26, 9),
);

void main() {
  // Toasts vibrate (a platform channel): the test binding answers it.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a newer save of the same lesson is merged, cells field by field', () {
    final older = _queued(
      body: {
        'topic': 'Old',
        'entries': [
          {'entryId': 1, 'attendanceStatus': 0, 'grade': 7},
          {'entryId': 2, 'attendanceStatus': 1},
        ],
      },
    );
    final newer = _queued(
      body: {
        'homework': 'Page 4',
        'entries': [
          {'entryId': 1, 'grade': 9},
          {'entryId': 3, 'attendanceStatus': 2},
        ],
      },
    );

    final merged = older.mergedWith(newer).body;
    expect(merged['topic'], 'Old');
    expect(merged['homework'], 'Page 4');
    final cells = {
      for (final cell in merged['entries'] as List)
        (cell as Map)['entryId']: cell,
    };
    // Cell 1 keeps its mark and takes the new grade; cells 2 and 3 are both there.
    expect(cells[1], {'entryId': 1, 'attendanceStatus': 0, 'grade': 9});
    expect(cells[2], {'entryId': 2, 'attendanceStatus': 1});
    expect(cells[3], {'entryId': 3, 'attendanceStatus': 2});
  });

  group('grades are merged only within one scale', () {
    Map<String, dynamic> grade(num value) => {
      'entries': [
        {'entryId': 1, 'attendanceStatus': 0, 'grade': value},
      ],
    };
    final attendanceOnly = {
      'entries': [
        {'entryId': 2, 'attendanceStatus': 1},
      ],
    };

    test('grades on the own scale take an older new type out', () {
      final merged = _queued(
        body: {'lessonType': 0, 'confirmGradeReset': true, ...grade(0)},
      ).mergedWith(_queued(body: grade(85))).body;
      expect(merged, grade(85));
    });

    test('a new type takes the older grades out, not the attendance', () {
      final merged = _queued(body: grade(9))
          .mergedWith(_queued(body: {'lessonType': 1}))
          .body;
      expect(merged, {
        'lessonType': 1,
        'entries': [
          {'entryId': 1, 'attendanceStatus': 0},
        ],
      });
    });

    test('attendance alone leaves the new type and its grades', () {
      final merged = _queued(body: {'lessonType': 1, ...grade(85)})
          .mergedWith(_queued(body: attendanceOnly))
          .body;
      expect(merged['lessonType'], 1);
      expect(merged['entries'], [
        ...grade(85)['entries'] as List,
        ...attendanceOnly['entries']!,
      ]);
    });
  });

  group('the queue in the phone', () {
    late FakeJournalRepository repo;
    late JournalOutboxStore store;
    late StreamController<bool> online;
    late ProviderContainer container;

    /// [offline]: the first, automatic send after reading the queue finds no connection.
    Future<void> start({
      List<QueuedLesson> seed = const [],
      bool offline = false,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final database = memoryDatabase();
      store = JournalOutboxStore(database, prefs);
      await store.save(seed);
      repo = FakeJournalRepository();
      if (offline) repo.saveError = _noConnection;
      online = StreamController<bool>.broadcast();
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(database),
          currentUserProvider.overrideWithValue(_mentor),
          journalRepositoryProvider.overrideWithValue(repo),
          isOnlineProvider.overrideWith((ref) => online.stream),
        ],
      );
      addTearDown(() {
        container.dispose();
        online.close();
      });
      // Keep the queue alive, like the app shell does.
      container.listen(journalOutboxProvider, (_, _) {});
      container.listen(isOnlineProvider, (_, _) {});
      await container.read(journalOutboxProvider.notifier).ready;
      // Let the automatic send after reading finish.
      await pumpEventQueue();
    }

    test(
      'enqueue keeps the save in the phone and merges the same lesson',
      () async {
        await start();
        final outbox = container.read(journalOutboxProvider.notifier);

        await outbox.enqueue(groupId: 1, lessonId: 10, body: {'topic': 'A'});
        await outbox.enqueue(groupId: 1, lessonId: 10, body: {'homework': 'B'});
        await outbox.enqueue(groupId: 1, lessonId: 11, body: {'topic': 'C'});

        expect(container.read(journalOutboxCountProvider), 2);
        final saved = await store.load();
        expect(saved, hasLength(2));
        expect(saved.first.body, {'topic': 'A', 'homework': 'B'});
      },
    );

    test('a connection coming back sends the queue and empties it', () async {
      await start(
        seed: [
          _queued(body: {'topic': 'A'}),
        ],
        offline: true,
      );
      expect(container.read(journalOutboxCountProvider), 1);
      repo.saveError = null;

      online
        ..add(false)
        ..add(true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(repo.savedBodies.single.$1, 10);
      expect(repo.savedBodies.single.$2, {'topic': 'A'});
      expect(container.read(journalOutboxCountProvider), 0);
      expect(await store.load(), isEmpty);
    });

    test('the queue of another account is never sent under this one', () async {
      await start(
        seed: [
          _queued(body: {'topic': 'mine'}),
          _queued(userId: '8', lessonId: 20),
        ],
      );
      await container.read(journalOutboxProvider.notifier).flush();

      expect(repo.savedBodies.map((sent) => sent.$1), [10]);
      // The other account's entry is still in the phone.
      expect((await store.load()).single.userId, '8');
    });

    test('a lost connection keeps everything for later', () async {
      await start(seed: [_queued(), _queued(lessonId: 11)], offline: true);
      await container.read(journalOutboxProvider.notifier).flush();

      expect(container.read(journalOutboxCountProvider), 2);
      expect(await store.load(), hasLength(2));
    });

    test(
      'a refusal of the server drops that entry: it would never work',
      () async {
        await start(seed: [_queued()], offline: true);
        repo.saveError = _forbidden;
        await container.read(journalOutboxProvider.notifier).flush();

        expect(container.read(journalOutboxCountProvider), 0);
        expect(await store.load(), isEmpty);
      },
    );

    test('a server that is down for a while loses nothing', () async {
      await start(
        seed: [
          _queued(body: {'topic': 'A'}),
        ],
        offline: true,
      );
      final outbox = container.read(journalOutboxProvider.notifier);
      final sounds = recordSounds();
      for (final status in [429, 500, 502, 503, 504]) {
        repo.saveError = ApiException(
          kind: status == 429
              ? ApiErrorKind.tooManyRequests
              : ApiErrorKind.unknown,
          statusCode: status,
        );
        await outbox.flush();
        expect(await store.load(), hasLength(1), reason: '$status');
      }

      expect(sounds, everyElement(AppSound.warning));
      expect(sounds, hasLength(5), reason: 'told each time that it waits');

      repo.saveError = null;
      await outbox.flush();
      expect(repo.savedBodies.single.$2, {'topic': 'A'});
      expect(await store.load(), isEmpty);
    });

    test('one lesson refused does not stop the others', () async {
      await start(
        seed: [
          _queued(body: {'topic': 'A'}),
          _queued(lessonId: 11, body: {'topic': 'B'}),
        ],
        offline: true,
      );
      repo
        ..saveError = null
        ..refusedLessons.add(10);
      await container.read(journalOutboxProvider.notifier).flush();

      expect(repo.savedBodies.single.$1, 11);
      expect(container.read(journalOutboxCountProvider), 0);
    });

    test('a type that would reset grades is left out, the marks go', () async {
      await start(
        seed: [
          _queued(
            body: {
              'lessonType': 0,
              'entries': [
                {'entryId': 1, 'attendanceStatus': 0, 'grade': 0},
              ],
            },
          ),
        ],
        offline: true,
      );
      // Here nobody can be asked whether the grades may go.
      repo
        ..saveError = null
        ..refuseGradeReset = true;
      await container.read(journalOutboxProvider.notifier).flush();

      expect(repo.savedBodies.single.$2, {
        'entries': [
          {'entryId': 1, 'attendanceStatus': 0},
        ],
      });
      expect(container.read(journalOutboxCountProvider), 0);
    });
  });
}
