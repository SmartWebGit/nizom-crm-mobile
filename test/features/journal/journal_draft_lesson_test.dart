import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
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
      overrides: [journalRepositoryProvider.overrideWithValue(repo)],
    );
    // Auto-dispose providers forget their state when nobody listens; the screen listens.
    container
      ..listen(journalDraftProvider(_key), (_, _) {})
      ..listen(journalDayProvider(_key), (_, _) {}, onError: (_, _) {});
    addTearDown(container.dispose);
  });

  final day = FakeJournalRepository().day;
  final sharipov = day.students[0]; // cell, entry 100

  JournalDraftNotifier notifier() =>
      container.read(journalDraftProvider(_key).notifier);
  JournalDraft draft() => container.read(journalDraftProvider(_key));

  group('exam switch', () {
    test('moving to the 0–100 scale resets the grades to 0', () {
      notifier()
        ..setEntryDetails(100, grade: 8)
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        );

      expect(draft().gradeOf(sharipov), 0);
      expect(draft().lessonType, LessonType.exam);
    });

    test('there and back: the grades are what they were', () {
      notifier()
        ..setEntryDetails(100, grade: 8, comment: 'Хорошо')
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        )
        // Typed on the 0–100 scale: means nothing on the lesson's own.
        ..setEntryDetails(100, grade: 85)
        ..setEntryDetails(101, grade: 70)
        ..setLessonType(
          LessonType.regular,
          original: LessonType.regular,
          students: day.students,
        );

      expect(draft().lessonType, isNull);
      expect(draft().gradeOf(sharipov), 8);
      expect(draft().commentOf(sharipov), 'Хорошо');
      expect(draft().gradeOf(day.students[1]), day.students[1].grade);
      expect(draft().changeCount, 1);
    });

    test('a switch without any grades only sets the type', () {
      notifier().setLessonType(
        LessonType.exam,
        original: LessonType.regular,
        students: day.students,
      );

      expect(draft().entries, isEmpty);
      expect(draft().lessonType, LessonType.exam);
    });

    test('switching back to the lesson\'s own type drops the change', () {
      notifier()
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        )
        ..setLessonType(
          LessonType.regular,
          original: LessonType.regular,
          students: day.students,
        );

      expect(draft().lessonType, isNull);
      expect(draft().isDirty, isFalse);
    });

    test('the scale it is on already: the grades typed on it stay', () {
      notifier()
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        )
        ..setEntryDetails(100, grade: 85)
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        );

      expect(draft().gradeOf(sharipov), 85);
    });

    test('a test there and back stays a test and keeps its grades', () {
      notifier()
        ..setEntryDetails(100, grade: 8)
        ..setLessonType(
          LessonType.exam,
          original: LessonType.test,
          students: day.students,
        )
        // The switch knows only "regular" and "exam".
        ..setLessonType(
          LessonType.regular,
          original: LessonType.test,
          students: day.students,
        );

      expect(draft().lessonType, isNull);
      expect(draft().gradeOf(sharipov), 8);
    });
  });

  group('teacher of the lesson', () {
    test('another teacher is a change, the original one is not', () {
      notifier().setMentor(5, original: 3);
      expect(draft().mentorId, 5);
      expect(draft().isDirty, isTrue);

      notifier().setMentor(3, original: 3);
      expect(draft().mentorId, isNull);
      expect(draft().isDirty, isFalse);
    });
  });

  group('save', () {
    test('sends the type, the teacher and the conflict confirmation', () async {
      await container.read(journalDayProvider(_key).future);
      notifier()
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        )
        ..setMentor(5, original: 3);

      final saved = await notifier().save(confirmMentorConflict: true);

      expect(saved, isTrue);
      final update = repo.saved.single.$2;
      expect(update.lessonType, LessonType.exam);
      expect(update.mentorId, 5);
      expect(update.confirmMentorConflict, isTrue);
      expect(draft().isDirty, isFalse, reason: 'cleared after a save');
    });

    test('keeps the draft when the server refuses', () async {
      notifier().setMentor(5, original: 3);
      repo.saveError = _forbidden;

      await expectLater(notifier().save(), throwsA(isA<ApiException>()));
      expect(draft().mentorId, 5);
      expect(draft().saving, isFalse);
    });

    test('what is typed during the request stays', () async {
      await container.read(journalDayProvider(_key).future);
      notifier().setTopic('Списки');
      final saving = notifier().save();
      notifier().setHomework('Стр. 4');
      await saving;

      expect(repo.saved.single.$2.homework, isNull);
      expect(draft().homework, 'Стр. 4');
      expect(draft().isDirty, isTrue);
      expect(draft().saving, isFalse);
    });

    test('taken back during the request: a change to save', () async {
      await container.read(journalDayProvider(_key).future);
      notifier()
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        )
        ..setMentor(5, original: 3);
      final saving = notifier().save();
      notifier()
        ..setLessonType(
          LessonType.regular,
          original: LessonType.regular,
          students: day.students,
        )
        ..setMentor(3, original: 3);
      await saving;

      expect(draft().lessonType, LessonType.regular);
      expect(draft().mentorId, 3);
      expect(draft().isDirty, isTrue);
    });

    test('an exam saved while something was typed is an exam', () async {
      await container.read(journalDayProvider(_key).future);
      notifier()
        ..setEntryDetails(100, grade: 8)
        ..setLessonType(
          LessonType.exam,
          original: LessonType.regular,
          students: day.students,
        );
      final saving = notifier().save();
      notifier().setTopic('Списки');
      await saving;

      // The lesson's own type is the exam now: the 8 was typed on the scale it has left.
      void setType(LessonType type) => notifier().setLessonType(
        type,
        original: LessonType.exam,
        students: day.students,
      );
      setType(LessonType.regular);
      setType(LessonType.exam);
      expect(draft().gradeOf(sharipov), 0);
    });

    test('thrown away during the request: only what is typed since', () async {
      await container.read(journalDayProvider(_key).future);
      notifier().setTopic('Списки');
      final saving = notifier().save();
      expect(notifier().hasUnsent, isFalse);
      notifier().setHomework('Стр. 4');
      expect(notifier().hasUnsent, isTrue);

      notifier().discard();
      expect(draft().saving, isTrue);
      expect(draft().topic, 'Списки');
      expect(draft().homework, isNull);
      expect(notifier().hasUnsent, isFalse);
      await saving;
      expect(repo.saved.single.$2.topic, 'Списки');
      expect(draft().isDirty, isFalse);
    });

    test('returns false and sends nothing when nothing changed', () async {
      expect(await notifier().save(), isFalse);
      expect(repo.saved, isEmpty);
    });
  });

  group('lessonOnDate', () {
    test('finds the lesson of that calendar day, or none', () {
      final lessons = [
        sampleLesson(), // 2000-01-10, id 10
        JournalLesson.fromJson({
          'id': 11,
          'lessonDate': '2000-01-12',
          'dayOfWeek': 3,
          'lessonType': 1,
          'status': 0,
          'canEdit': true,
          'canSetHeld': true,
        }),
      ];

      expect(lessonOnDate(lessons, DateTime(2000, 1, 12))?.id, 11);
      expect(lessonOnDate(lessons, DateTime(2000, 1, 13)), isNull);
    });
  });
}
