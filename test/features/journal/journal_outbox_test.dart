import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_journal_repository.dart';

const _noConnection = ApiException(kind: ApiErrorKind.noConnection);
const _forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);
const _mentor = AuthUser(id: '7', fullName: 'Ментор', role: Role.mentor);
const _key = (groupId: 1, lessonId: 10);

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

  group('the queue in the phone', () {
    late FakeJournalRepository repo;
    late JournalOutboxStore store;
    late StreamController<bool> online;
    late ProviderContainer container;

    Future<void> start({List<QueuedLesson> seed = const []}) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = JournalOutboxStore(prefs);
      await store.save(seed);
      repo = FakeJournalRepository();
      online = StreamController<bool>.broadcast();
      container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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
        final saved = store.load();
        expect(saved, hasLength(2));
        expect(saved.first.body, {'topic': 'A', 'homework': 'B'});
      },
    );

    test('a connection coming back sends the queue and empties it', () async {
      await start(
        seed: [
          _queued(body: {'topic': 'A'}),
        ],
      );
      expect(container.read(journalOutboxCountProvider), 1);

      online
        ..add(false)
        ..add(true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(repo.savedBodies.single.$1, 10);
      expect(repo.savedBodies.single.$2, {'topic': 'A'});
      expect(container.read(journalOutboxCountProvider), 0);
      expect(store.load(), isEmpty);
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
      expect(store.load().single.userId, '8');
    });

    test('a lost connection keeps everything for later', () async {
      await start(seed: [_queued(), _queued(lessonId: 11)]);
      repo.saveError = _noConnection;
      await container.read(journalOutboxProvider.notifier).flush();

      expect(container.read(journalOutboxCountProvider), 2);
      expect(store.load(), hasLength(2));
    });

    test(
      'a refusal of the server drops that entry: it would never work',
      () async {
        await start(seed: [_queued()]);
        repo.saveError = _forbidden;
        await container.read(journalOutboxProvider.notifier).flush();

        expect(container.read(journalOutboxCountProvider), 0);
        expect(store.load(), isEmpty);
      },
    );
  });

  test(
    'saving without a connection queues the draft instead of failing',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = FakeJournalRepository()..saveError = _noConnection;
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserProvider.overrideWithValue(_mentor),
          journalRepositoryProvider.overrideWithValue(repo),
          isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
        ],
      );
      addTearDown(container.dispose);
      container
        ..listen(journalOutboxProvider, (_, _) {})
        ..listen(journalDraftProvider(_key), (_, _) {})
        ..listen(journalDayProvider(_key), (_, _) {}, onError: (_, _) {});
      await container.read(journalDayProvider(_key).future);

      final student = repo.day.students.first;
      final notifier = container.read(journalDraftProvider(_key).notifier)
        ..setAttendance(student, AttendanceStatus.present);

      expect(await notifier.save(), isTrue);

      final JournalDraft draft = container.read(journalDraftProvider(_key));
      expect(draft.queued, isTrue);
      expect(draft.saving, isFalse);
      expect(container.read(journalOutboxCountProvider), 1);
      expect(JournalOutboxStore(prefs).load().single.body['entries'], [
        {'entryId': student.entryId, 'attendanceStatus': 0},
      ]);

      // A new edit is a draft that is not queued yet.
      container
          .read(journalDraftProvider(_key).notifier)
          .setAttendance(student, AttendanceStatus.late);
      expect(container.read(journalDraftProvider(_key)).queued, isFalse);
    },
  );
}
