import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/grade_reset.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_draft.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson_update.dart';
import 'package:nizom_crm_mobile/features/journal/domain/queued_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_day_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/test_app.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();
const _key = (groupId: 1, lessonId: 10);

const _asksReset = ApiException(
  kind: ApiErrorKind.unknown,
  statusCode: 409,
  code: gradeResetCode,
  serverMessage: 'Оценки урока будут обнулены: 1',
);

/// Refuses an exam that stops being one until the request says that the grades may go.
class _AskingRepository extends FakeJournalRepository {
  _AskingRepository({super.day}) : super(lessons: [sampleLesson()]);

  final List<JournalLessonUpdate> asked = [];

  /// When set, the answer waits for it (a slow network).
  Completer<void>? askGate;

  @override
  Future<void> saveLesson(int lessonId, JournalLessonUpdate update) async {
    asked.add(update);
    await askGate?.future;
    if (update.lessonType == LessonType.regular && !update.confirmGradeReset) {
      throw _asksReset;
    }
    return super.saveLesson(lessonId, update);
  }
}

JournalDay _exam({num? grade}) => JournalDay.fromJson(
  sampleDayJson(
    lessonType: 1,
    students: [
      {
        'studentId': 1,
        'studentName': 'Шарипов Рустам',
        'entryId': 100,
        'attendanceStatus': 0,
        'grade': grade,
      },
    ],
  ),
);

/// A button that saves the draft of [_key]; the draft is kept alive as on the screen.
class _SaveButton extends ConsumerWidget {
  const _SaveButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(journalActiveLessonProvider(1))
      ..watch(journalDayProvider(_key))
      ..watch(journalDraftProvider(_key));
    return TextButton(
      onPressed: () => saveJournalDraft(context, ref, _key),
      child: const Text('save'),
    );
  }
}

Future<JournalDraftNotifier> _pump(
  WidgetTester tester,
  FakeJournalRepository repo, {
  Widget child = const _SaveButton(),
}) async {
  await pumpApp(
    tester,
    child,
    overrides: [
      journalRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWithValue(Role.mentor),
      isReadOnlyProvider.overrideWithValue(false),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(_SaveButton)),
  );
  return container.read(journalDraftProvider(_key).notifier);
}

void main() {
  group('JournalLessonUpdate', () {
    test('the agreement goes only together with a new type', () {
      expect(
        const JournalLessonUpdate(
          lessonType: LessonType.regular,
          confirmGradeReset: true,
        ).toJson(),
        {'lessonType': 0, 'confirmGradeReset': true},
      );
      expect(
        const JournalLessonUpdate(topic: 'A', confirmGradeReset: true).toJson(),
        {'topic': 'A'},
      );
      expect(
        const JournalLessonUpdate(lessonType: LessonType.regular).toJson(),
        {'lessonType': 0},
      );
    });
  });

  testWidgets('grades named in the question are not asked about again', (
    tester,
  ) async {
    final repo = _AskingRepository(day: _exam(grade: 85));
    final notifier = await _pump(tester, repo);
    // The lesson sheet has asked "1 student has a grade, reset?" by now.
    notifier.setLessonType(
      LessonType.regular,
      original: LessonType.exam,
      students: repo.day.students,
    );

    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalSwitchLessonTitle), findsNothing);
    expect(repo.asked, hasLength(1));
    expect(repo.saved.single.$2.confirmGradeReset, isTrue);
  });

  testWidgets('grades put by somebody else meanwhile: asks, then sends again', (
    tester,
  ) async {
    // No grade on this phone, so nothing was asked; the server knows of one.
    final repo = _AskingRepository(day: _exam());
    final notifier = await _pump(tester, repo);
    notifier.setLessonType(
      LessonType.regular,
      original: LessonType.exam,
      students: repo.day.students,
    );

    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalSwitchLessonTitle), findsOneWidget);
    expect(find.text(_l10n.journalGradesResetDesc), findsOneWidget);
    expect(repo.saved, isEmpty);

    await tester.tap(find.text(_l10n.journalSwitchAndReset));
    await tester.pumpAndSettle();
    expect(repo.saved.single.$2.confirmGradeReset, isTrue);
  });

  group('left before the server asks', () {
    late _AskingRepository repo;
    late ValueNotifier<bool> shown;

    /// Saves a regular lesson out of an exam and leaves before the answer. [build]: the button, and
    /// what is there once [shown] is false. [leave]: how the person leaves.
    Future<void> saveAndLeave(
      WidgetTester tester, {
      required Widget Function(bool shown) build,
      required void Function(ProviderContainer container) leave,
    }) async {
      repo = _AskingRepository(day: _exam())
        ..lessons = [sampleLesson(), sampleLesson(id: 11)]
        ..askGate = Completer<void>();
      shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      final notifier = await _pump(
        tester,
        repo,
        child: ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, value, _) => build(value),
        ),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(_SaveButton)),
      );
      container.read(journalNavProvider(1).notifier).selectLesson(10);
      notifier.setLessonType(
        LessonType.regular,
        original: LessonType.exam,
        students: repo.day.students,
      );
      await tester.pump();
      await tester.tap(find.text('save'));
      await tester.pump();
      leave(container);
      await tester.pump();
      repo.askGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text(_l10n.journalSwitchLessonTitle), findsNothing);
      expect(
        find.text(_l10n.journalKeptUnsaved('FL-01 · Пн, 10\u00A0янв')),
        findsOneWidget,
      );
      expect(repo.saved, isEmpty);
    }

    testWidgets('the screen is closed: the lesson keeps the change', (
      tester,
    ) async {
      await saveAndLeave(
        tester,
        build: (shown) => shown ? const _SaveButton() : const SizedBox.shrink(),
        leave: (_) => shown.value = false,
      );
      shown.value = true;
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(_SaveButton)),
      );
      expect(
        container.read(journalDraftProvider(_key)).lessonType,
        LessonType.regular,
      );
    });

    testWidgets('another lesson is open', (tester) async {
      await saveAndLeave(
        tester,
        build: (_) => const _SaveButton(),
        leave: (container) =>
            container.read(journalNavProvider(1).notifier).selectLesson(11),
      );
    });

    testWidgets('another section of the app is open', (tester) async {
      await saveAndLeave(
        tester,
        build: (shown) =>
            TickerMode(enabled: shown, child: const _SaveButton()),
        leave: (_) => shown.value = false,
      );
    });
  });

  testWidgets('"Cancel" sends nothing and keeps the changes', (tester) async {
    final repo = _AskingRepository(day: _exam());
    final notifier = await _pump(tester, repo);
    notifier.setLessonType(
      LessonType.regular,
      original: LessonType.exam,
      students: repo.day.students,
    );

    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();

    expect(repo.saved, isEmpty);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_SaveButton)),
    );
    final JournalDraft draft = container.read(journalDraftProvider(_key));
    expect(draft.lessonType, LessonType.regular);
    expect(draft.saving, isFalse);
  });

  group('a mentor after the 7 days', () {
    FakeJournalRepository closed({int status = 0}) => FakeJournalRepository(
      day: JournalDay.fromJson(
        sampleDayJson(canSetHeld: false, status: status),
      ),
    );

    testWidgets('marks are saved, but the toast says the lesson is not held', (
      tester,
    ) async {
      final repo = closed();
      final notifier = await _pump(tester, repo);
      notifier.setAttendance(repo.day.students.first, AttendanceStatus.present);
      await tester.tap(find.text('save'));
      await tester.pumpAndSettle();

      expect(repo.saved, hasLength(1));
      expect(find.text(_l10n.journalHeldWindowSaved), findsOneWidget);
      expect(find.text(_l10n.journalSaved), findsNothing);
    });

    testWidgets('a topic alone or a held lesson is an ordinary save', (
      tester,
    ) async {
      final repo = closed();
      final notifier = await _pump(tester, repo);
      notifier.setTopic('Списки');
      await tester.tap(find.text('save'));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.journalSaved), findsOneWidget);
      expect(find.text(_l10n.journalHeldWindowSaved), findsNothing);
    });
  });

  group('QueuedLesson.withoutLessonType', () {
    QueuedLesson queued(Map<String, dynamic> body) => QueuedLesson(
      userId: '7',
      groupId: 1,
      lessonId: 10,
      body: body,
      queuedAt: DateTime(2026, 12, 23, 9),
    );

    test('keeps the marks, the topic and the comments', () {
      final rest = queued({
        'topic': 'A',
        'lessonType': 0,
        'entries': [
          {'entryId': 1, 'attendanceStatus': 0, 'grade': 0},
          {'entryId': 2, 'grade': 9},
          {'entryId': 3, 'comment': 'Молодец'},
        ],
      }).withoutLessonType();

      expect(rest.body, {
        'topic': 'A',
        'entries': [
          {'entryId': 1, 'attendanceStatus': 0},
          {'entryId': 3, 'comment': 'Молодец'},
        ],
      });
    });

    test('nothing but the type leaves nothing to send', () {
      expect(queued({'lessonType': 0}).withoutLessonType().body, isEmpty);
    });
  });
}
