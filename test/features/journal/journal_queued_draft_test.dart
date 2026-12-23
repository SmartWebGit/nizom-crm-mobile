import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_outbox_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_database.dart';
import 'support/fake_journal_repository.dart';

const _noConnection = ApiException(kind: ApiErrorKind.noConnection);
const _forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);
const _mentor = AuthUser(id: '7', fullName: 'Ментор', role: Role.mentor);
const _key = (groupId: 1, lessonId: 10);

/// The draft of a lesson together with the phone's queue: what is typed, what waits and what the
/// server gets.
void main() {
  // Toasts vibrate (a platform channel): the test binding answers it.
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeJournalRepository repo;
  late ProviderContainer container;
  late JournalOutboxStore store;

  JournalDraft draft() => container.read(journalDraftProvider(_key));
  JournalDraftNotifier notifier() =>
      container.read(journalDraftProvider(_key).notifier);
  JournalOutbox outbox() => container.read(journalOutboxProvider.notifier);

  /// What waits for the lesson.
  Map<String, dynamic>? waiting() => outbox().waitingFor(10)?.body;

  /// The lesson on screen; the returned call takes it off.
  Future<void Function()> openLesson() async {
    final watches = [
      container.listen(journalDraftProvider(_key), (_, _) {}),
      container.listen(journalDayProvider(_key), (_, _) {}, onError: (_, _) {}),
    ];
    await container.read(journalDayProvider(_key).future);
    return () {
      for (final watch in watches) {
        watch.close();
      }
    };
  }

  /// The connection is lost: the next saves stay in the phone.
  void goOffline() => repo.saveError = _noConnection;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final database = memoryDatabase();
    store = JournalOutboxStore(database, prefs);
    repo = FakeJournalRepository();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(database),
        currentUserProvider.overrideWithValue(_mentor),
        journalRepositoryProvider.overrideWithValue(repo),
        isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
      ],
    );
    addTearDown(container.dispose);
    // The app shell keeps the queue alive.
    container.listen(journalOutboxProvider, (_, _) {});
    await outbox().ready;
  });

  test('a save without a connection waits instead of failing', () async {
    await openLesson();
    goOffline();
    final student = repo.day.students.first;
    notifier().setAttendance(student, AttendanceStatus.present);
    expect(await notifier().save(), isTrue);

    expect(draft().queued, isTrue);
    expect(draft().isDirty, isFalse);
    expect(draft().saving, isFalse);
    expect((await store.load()).single.body, {
      'entries': [
        {'entryId': student.entryId, 'attendanceStatus': 0},
      ],
    });

    // A new edit is a draft that is not queued yet.
    notifier().setAttendance(student, AttendanceStatus.late);
    expect(draft().queued, isFalse);
    expect(draft().isDirty, isTrue);
  });

  test('the lesson opened again shows what waits', () async {
    final close = await openLesson();
    goOffline();
    notifier()
      ..setTopic('Списки')
      ..setMentor(5, original: 3)
      ..setEntryDetails(
        100,
        grade: 8.5,
        bonusPoints: 2,
        comment: 'Хорошо',
        category: CommentCategory.positive,
      );
    await notifier().save();
    close();
    await container.pump();
    expect(container.read(journalDraftProvider(_key).exists), isFalse);

    await openLesson();
    final student = repo.day.students.first;
    expect(draft().queued, isTrue);
    expect(draft().topic, 'Списки');
    expect(draft().mentorId, 5);
    expect(draft().gradeOf(student), 8.5);
    expect(draft().bonusOf(student), 2);
    expect(draft().commentOf(student), 'Хорошо');
    expect(draft().categoryOf(student), CommentCategory.positive);

    // Later edits thrown away: what waits stays as it was.
    notifier()
      ..setTopic('Другое')
      ..discard();
    expect(draft().topic, 'Списки');
    expect(draft().queued, isTrue);
  });

  group('taken back after it was queued', () {
    /// An exam with a grade, turned into a regular lesson without a connection.
    Future<void> queueRegular() async {
      repo.day = JournalDay.fromJson(
        sampleDayJson(
          lessonType: 1,
          students: [
            {
              'studentId': 1,
              'studentName': 'Шарипов Рустам',
              'entryId': 100,
              'attendanceStatus': 0,
              'grade': 60,
            },
          ],
        ),
      );
      await openLesson();
      goOffline();
      notifier().setLessonType(
        LessonType.regular,
        original: LessonType.exam,
        students: repo.day.students,
      );
      await notifier().save();
      expect(waiting(), {
        'lessonType': 0,
        'confirmGradeReset': true,
        'entries': [
          {'entryId': 100, 'grade': 0.0},
        ],
      });
    }

    void backToExam() => notifier().setLessonType(
      LessonType.exam,
      original: LessonType.exam,
      students: repo.day.students,
    );

    test('the exam again: by name, with the grades it had', () async {
      await queueRegular();
      backToExam();
      expect(draft().gradeOf(repo.day.students.single), 60);
      expect(draft().isDirty, isTrue);
      await notifier().save();
      expect(waiting(), {
        'lessonType': 1,
        'confirmGradeReset': true,
        'entries': [
          {'entryId': 100, 'grade': 60.0},
        ],
      });

      notifier().setEntryDetails(100, grade: 85);
      await notifier().save();
      expect((waiting()!['entries'] as List).single, {
        'entryId': 100,
        'grade': 85.0,
      });
    });

    test('not saved yet when the queue goes: the exam is to save', () async {
      await queueRegular();
      backToExam();
      repo.saveError = null;
      await outbox().flush();
      await pumpEventQueue();
      expect(repo.savedBodies.single.$2['lessonType'], 0);
      expect(draft().isDirty, isTrue);

      await notifier().save();
      expect(repo.saved.single.$2.toJson(), {
        'lessonType': 1,
        'confirmGradeReset': true,
        'entries': [
          {'entryId': 100, 'grade': 60.0},
        ],
      });
      expect(draft().isDirty, isFalse);
    });

    test('the same with the teacher', () async {
      await openLesson();
      goOffline();
      notifier().setMentor(5, original: 3);
      await notifier().save();
      notifier().setMentor(3, original: 3);
      repo.saveError = null;
      await outbox().flush();
      await pumpEventQueue();
      expect(repo.savedBodies.single.$2['mentorId'], 5);
      expect(draft().mentorId, 3);
      expect(draft().isDirty, isTrue);

      await notifier().save();
      expect(repo.saved.single.$2.mentorId, 3);
    });
  });

  test('what the person agreed to is not asked again from the queue', () async {
    await openLesson();
    goOffline();
    notifier().setMentor(5, original: 3);
    await notifier().save(confirmMentorConflict: true);
    expect(waiting()!['confirmMentorConflict'], isTrue);

    notifier().setTopic('Списки');
    await notifier().save();
    expect(waiting(), {
      'topic': 'Списки',
      'mentorId': 5,
      'confirmMentorConflict': true,
    });

    // Another teacher is another question.
    notifier().setMentor(6, original: 3);
    await notifier().save();
    expect(waiting()!['confirmMentorConflict'], isFalse);
  });

  test('left while a save without a connection was on its way', () async {
    final close = await openLesson();
    goOffline();
    notifier().setTopic('Списки');
    repo.saveGate = Completer<void>();
    final saving = notifier().save();
    close();
    await container.pump();
    repo.saveGate!.complete();
    expect(await saving, isTrue);

    expect(waiting(), {'topic': 'Списки'});
  });

  group('the queue goes to the server', () {
    test('the draft that was queued is done', () async {
      await openLesson();
      goOffline();
      notifier().setTopic('Списки');
      await notifier().save();
      repo.saveError = null;
      await outbox().flush();
      await pumpEventQueue();

      expect(repo.savedBodies.single.$2, {'topic': 'Списки'});
      expect(draft().isDirty, isFalse);
      expect(draft().queued, isFalse);
      expect(draft().topic, isNull);
    });

    test('edits made since then stay, unsaved', () async {
      await openLesson();
      goOffline();
      final student = repo.day.students.first;
      notifier().setTopic('Списки');
      await notifier().save();
      notifier().setAttendance(student, AttendanceStatus.late);
      repo.saveError = null;
      await outbox().flush();
      await pumpEventQueue();

      expect(repo.savedBodies.single.$2, {'topic': 'Списки'});
      expect(draft().attendanceOf(student), AttendanceStatus.late);
      expect(draft().isDirty, isTrue);
      expect(draft().inQueue, isFalse);
    });

    test('refused: the changes are on screen again, not saved', () async {
      await openLesson();
      goOffline();
      notifier().setTopic('Списки');
      await notifier().save();
      repo.saveError = _forbidden;
      await outbox().flush();

      expect(container.read(journalOutboxCountProvider), 0);
      expect(draft().topic, 'Списки');
      expect(draft().queued, isFalse);
      expect(draft().isDirty, isTrue);
    });

    test('a save made meanwhile comes after the older version', () async {
      await openLesson();
      goOffline();
      notifier().setTopic('Списки');
      await notifier().save();
      repo
        ..saveError = null
        ..queueGate = Completer<void>();
      final flush = outbox().flush();
      await pumpEventQueue();
      notifier().setTopic('Циклы');
      final saving = notifier().save();
      await pumpEventQueue();
      expect(repo.saved, isEmpty);

      repo.queueGate!.complete();
      await flush;
      expect(await saving, isTrue);
      await pumpEventQueue();
      expect(repo.savedBodies.single.$2, {'topic': 'Списки'});
      expect(repo.saved.single.$2.topic, 'Циклы');
      expect(draft().isDirty, isFalse);
      expect(draft().saving, isFalse);
    });

    test('a save on its way is not let go by the news of the queue', () async {
      await openLesson();
      goOffline();
      notifier().setTopic('Списки');
      await notifier().save();
      repo
        ..saveError = null
        ..dayGate = Completer<void>();
      await outbox().flush();
      // The lesson is being read again; meanwhile one more mark is made and saved.
      repo.saveGate = Completer<void>();
      notifier().setAttendance(
        repo.day.students.first,
        AttendanceStatus.present,
      );
      final saving = notifier().save();
      repo.dayGate!.complete();
      await pumpEventQueue();
      expect(draft().saving, isTrue, reason: '"Save" would send it twice');

      repo.saveGate!.complete();
      await saving;
      expect(repo.saved, hasLength(1));
      expect(draft().isDirty, isFalse);
      expect(draft().saving, isFalse);
    });

    test('saved again while it was on its way: the newer one waits', () async {
      await openLesson();
      goOffline();
      notifier().setTopic('Списки');
      await notifier().save();
      repo.saveError = null;
      final flush = outbox().flush();
      await outbox().enqueue(
        groupId: 1,
        lessonId: 10,
        body: {'topic': 'Циклы'},
        replaces: true,
      );
      await flush;

      expect(waiting(), {'topic': 'Циклы'});
      expect((await store.load()).single.body, {'topic': 'Циклы'});
    });
  });

  test(
    'a save that went through takes the older one out of the queue',
    () async {
      await openLesson();
      goOffline();
      final student = repo.day.students.first;
      notifier().setAttendance(student, AttendanceStatus.absent);
      await notifier().save();
      // The connection is back, the queue has not noticed it yet.
      repo.saveError = null;
      notifier().setAttendance(student, AttendanceStatus.present);
      await notifier().save();
      await outbox().flush();

      expect(
        repo.saved.single.$2.entries.single.attendance,
        AttendanceStatus.present,
      );
      expect(repo.savedBodies, isEmpty, reason: 'would undo the newer mark');
      expect(await store.load(), isEmpty);
      expect(draft().isDirty, isFalse);
    },
  );
}
