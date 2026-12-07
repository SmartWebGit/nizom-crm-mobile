import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/utils/provider_retry.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';

import 'support/fake_journal_repository.dart';

const _key = (groupId: 1, lessonId: 10);
const _forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);

void main() {
  late FakeJournalRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeJournalRepository();
    container = ProviderContainer(
      retry: noProviderRetry,
      overrides: [journalRepositoryProvider.overrideWithValue(repo)],
    );
    // Auto-dispose providers forget their state when nobody listens; the screen listens.
    container
      ..listen(journalDraftProvider(_key), (_, _) {})
      // A failed load is part of some tests; without `onError` Riverpod would rethrow it.
      ..listen(journalDayProvider(_key), (_, _) {}, onError: (_, _) {});
    addTearDown(container.dispose);
  });

  final day = FakeJournalRepository().day;
  final sharipov = day.students[0]; // cell, not marked
  final karimova = day.students[1]; // cell, absent
  final nazarov = day.students[2]; // no cell

  Future<void> loadDay() => container.read(journalDayProvider(_key).future);
  JournalDraftNotifier notifier() =>
      container.read(journalDraftProvider(_key).notifier);
  JournalDraft draft() => container.read(journalDraftProvider(_key));

  test('starts clean', () {
    expect(draft().isDirty, isFalse);
  });

  test('a tap on the chip walks the cycle', () {
    notifier().cycleAttendance(sharipov);
    expect(draft().attendanceOf(sharipov), AttendanceStatus.present);

    notifier().cycleAttendance(sharipov);
    expect(draft().attendanceOf(sharipov), AttendanceStatus.late);

    // Another student keeps her saved mark until she is tapped.
    expect(draft().attendanceOf(karimova), AttendanceStatus.absent);
    notifier().cycleAttendance(karimova);
    expect(draft().attendanceOf(karimova), AttendanceStatus.excused);
  });

  test('a student without a cell is never marked', () {
    notifier().cycleAttendance(nazarov);
    expect(draft().entries, isEmpty);

    notifier().markUnmarkedPresent(day.students);
    expect(draft().attendanceOf(nazarov), isNull);
    expect(draft().entries.keys, [100], reason: 'only the one unmarked cell');
  });

  test('"all present" only takes the unmarked ones', () {
    notifier().markUnmarkedPresent(day.students);
    expect(draft().attendanceOf(sharipov), AttendanceStatus.present);
    expect(draft().attendanceOf(karimova), AttendanceStatus.absent);
  });

  test('the cell sheet result is merged into the cell, not replacing it', () {
    notifier()
      ..cycleAttendance(sharipov)
      ..setEntryDetails(100, grade: 8)
      ..setEntryDetails(
        100,
        comment: 'Хорошо',
        category: CommentCategory.positive,
      );
    expect(draft().attendanceOf(sharipov), AttendanceStatus.present);
    expect(draft().gradeOf(sharipov), 8);
    expect(draft().commentOf(sharipov), 'Хорошо');
    expect(draft().categoryOf(sharipov), CommentCategory.positive);
  });

  test('topic and homework make the draft dirty', () {
    notifier().setTopic('Состояние');
    expect(draft().isDirty, isTrue);
    expect(draft().topic, 'Состояние');
    notifier().setHomework('Читать');
    expect(draft().homework, 'Читать');
  });

  test(
    'save sends the changes, reloads the lesson and clears the draft',
    () async {
      await loadDay();
      expect(repo.dayLoads, 1);

      notifier()
        ..setTopic('Состояние')
        ..cycleAttendance(sharipov)
        ..setEntryDetails(100, grade: 9);
      await notifier().save();

      expect(repo.saved, hasLength(1));
      final (lessonId, update) = repo.saved.single;
      expect(lessonId, 10);
      expect(update.toJson(), {
        'topic': 'Состояние',
        'entries': [
          {'entryId': 100, 'grade': 9.0, 'attendanceStatus': 0},
        ],
      });
      expect(repo.dayLoads, 2, reason: 'the lesson is reloaded after the save');
      expect(draft().isDirty, isFalse);
      expect(draft().saving, isFalse);
    },
  );

  test('a refused save keeps everything the mentor typed', () async {
    repo.saveError = _forbidden;
    notifier()
      ..setTopic('Состояние')
      ..cycleAttendance(sharipov);

    await expectLater(notifier().save(), throwsA(_forbidden));

    expect(draft().saving, isFalse);
    expect(draft().isDirty, isTrue);
    expect(draft().topic, 'Состояние');
    expect(draft().attendanceOf(sharipov), AttendanceStatus.present);
    expect(repo.saved, isEmpty);

    // Once the server agrees, the same draft goes out.
    repo.saveError = null;
    await notifier().save();
    expect(repo.saved, hasLength(1));
    expect(draft().isDirty, isFalse);
  });

  test('a failed reload after a good save still clears the draft', () async {
    await loadDay();
    notifier().setTopic('Состояние');
    repo.getError = const ApiException(kind: ApiErrorKind.noConnection);

    await notifier().save();

    expect(repo.saved, hasLength(1));
    expect(draft().isDirty, isFalse);
  });

  test('nothing to save, nothing is sent', () async {
    await notifier().save();
    expect(repo.saved, isEmpty);
  });

  test('held by hand reloads the lesson', () async {
    await loadDay();
    await container.read(journalActionsProvider).setHeld(_key, isHeld: true);

    expect(repo.heldCalls, [(10, true)]);
    expect(repo.dayLoads, 2);
  });

  test(
    'a refused "held" is thrown to the screen and nothing reloads',
    () async {
      await loadDay();
      repo.heldError = const ApiException(
        kind: ApiErrorKind.badRequest,
        statusCode: 400,
      );

      await expectLater(
        container.read(journalActionsProvider).setHeld(_key, isHeld: true),
        throwsA(isA<ApiException>()),
      );
      expect(repo.dayLoads, 1);
    },
  );
}
