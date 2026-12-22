import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/database/app_database.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_skeleton.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_lesson_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_status_badge.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_name_status.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_summary.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_stepper.dart';
import 'package:nizom_crm_mobile/shared/widgets/grade_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/memory_database.dart';
import '../../support/record_sounds.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// The body of the day screen and its pinned save bar, on a 360 dp wide phone.
Future<void> _pump(
  WidgetTester tester,
  FakeJournalRepository repo, {
  Role role = Role.mentor,
  bool readOnly = false,
  double textScale = 1,
  List<Override> extra = const [],
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1200);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        journalRepositoryProvider.overrideWithValue(repo),
        currentRoleProvider.overrideWithValue(role),
        isReadOnlyProvider.overrideWithValue(readOnly),
        ...extra,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        // The same side margin as on the real screen, so the row is as narrow as it is there.
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: JournalDayBody(groupId: 1),
          ),
          bottomNavigationBar: JournalSaveBar(groupId: 1),
        ),
      ),
    ),
  );
}

FakeJournalRepository _repo({JournalDay? day}) =>
    FakeJournalRepository(lessons: [sampleLesson()], day: day);

/// Sharipov is present with 8 + 2 and a comment, Karimova is absent: a day that has something to read.
JournalDay _dayWithComment() => JournalDay.fromJson(
  sampleDayJson(
    students: [
      {
        'studentId': 1,
        'studentName': 'Шарипов Рустам',
        'entryId': 100,
        'attendanceStatus': 0,
        'grade': 8,
        'bonusPoints': 2,
        'comment': 'Молодец',
        'commentCategory': 1,
        'audit': sampleAuditJson(),
      },
      {
        'studentId': 2,
        'studentName': 'Каримова Мадина',
        'entryId': 101,
        'attendanceStatus': 1,
      },
    ],
  ),
);

/// Looks only inside the open cell sheet: the topic fields of the lesson are on screen too.
Finder _inSheet(Finder finder) =>
    find.descendant(of: find.byType(JournalEntrySheet), matching: finder);

/// "Save" of the pinned bar (the lesson sheet has one too, but only while it is open).
Finder _saveButton() => find.widgetWithText(AppButton, _l10n.journalEntrySave);

/// Looks only inside the open student sheet.
Finder _inStudentSheet(Finder finder) =>
    find.descendant(of: find.byType(JournalStudentSheet), matching: finder);

/// The "present" key in the row of [name].
Finder _presentKeyOf(String name) => find.descendant(
  of: find.ancestor(
    of: find.text(name),
    matching: find.byType(JournalStudentRow),
  ),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is StatusKey && widget.status == AttendanceStatus.present,
  ),
);

void main() {
  testWidgets('the status bar of the summary is drawn, not 0 high', (
    tester,
  ) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();

    final bar = find.descendant(
      of: find.byType(JournalSummary),
      matching: find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == AppSpacing.s2h,
      ),
    );
    final parts = find.descendant(of: bar, matching: find.byType(ColoredBox));

    expect(parts, findsWidgets);
    for (final part in parts.evaluate()) {
      expect(part.size!.height, AppSpacing.s2h);
    }
  });

  testWidgets('shows the skeleton while loading, then the day', (tester) async {
    final gate = Completer<void>();
    final repo = _repo()..monthsGate = gate;
    await _pump(tester, repo);
    await tester.pump();

    expect(find.byType(JournalDaySkeleton), findsOneWidget);
    expect(find.text('Шарипов Р.'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(JournalDaySkeleton), findsNothing);
    expect(find.text('Шарипов Р.'), findsOneWidget);
  });

  testWidgets('a failed load shows the error, "Retry" loads again', (
    tester,
  ) async {
    final repo = _repo()
      ..getError = const ApiException(kind: ApiErrorKind.noConnection);
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text(_l10n.retry), findsOneWidget);

    repo.getError = null;
    await tester.tap(find.text(_l10n.retry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsNothing);
    expect(find.text('Шарипов Р.'), findsOneWidget);
  });

  testWidgets('a group without lessons shows the empty state', (tester) async {
    final repo = FakeJournalRepository(months: const <JournalMonth>[]);
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text(_l10n.journalNoLessons), findsOneWidget);
  });

  testWidgets(
    'a mentor sees the students and a save bar that waits for a change',
    (tester) async {
      await _pump(tester, _repo());
      await tester.pumpAndSettle();

      expect(find.text('Шарипов Р.'), findsOneWidget);
      expect(find.text('Каримова М.'), findsOneWidget);
      expect(find.text('Назаров Ф.'), findsOneWidget);
      // The student without a cell says so and has no chip.
      expect(find.text(_l10n.journalNoEntry), findsOneWidget);

      // Only Karimova is marked (absent), of the two students who have a cell.
      expect(find.text('1/2'), findsOneWidget);
      // Nothing changed yet: no bar at the bottom.
      expect(_saveButton(), findsNothing);
    },
  );

  testWidgets('a tap on the chip marks the student, "Save" sends it', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    // Sharipov is "not marked": his "present" key marks him.
    final played = recordSounds();
    await tester.tap(_presentKeyOf('Шарипов Р.'));
    await tester.pumpAndSettle();

    // One change waits: "1 change · not saved".
    // The bar shows the two halves of the string one under the other.
    for (final line in _l10n.journalChanges(1).split(' · ')) {
      expect(find.text(line), findsOneWidget);
    }
    expect(tester.widget<AppButton>(_saveButton()).onPressed, isNotNull);

    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(repo.saved, hasLength(1));
    final (lessonId, update) = repo.saved.single;
    expect(lessonId, 10);
    expect(update.toJson(), {
      'entries': [
        {'entryId': 100, 'attendanceStatus': 0},
      ],
    });
    expect(find.text(_l10n.journalSaved), findsOneWidget);
    // He was the last one without a mark: the lesson is done.
    expect(played, [AppSound.on, AppSound.lesson]);
  });

  testWidgets('a changed mark of a finished lesson is an ordinary save', (
    tester,
  ) async {
    await _pump(tester, _repo(day: _dayWithComment()));
    await tester.pumpAndSettle();

    final played = recordSounds();
    await tester.tap(_presentKeyOf('Каримова М.'));
    await tester.pumpAndSettle();
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalSaved), findsOneWidget);
    expect(played, [AppSound.on, AppSound.success]);
  });

  testWidgets(
    'without a connection the save waits in the queue, the button says so',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final database = memoryDatabase();
      final repo = _repo()
        ..saveError = const ApiException(kind: ApiErrorKind.noConnection);
      await _pump(
        tester,
        repo,
        extra: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(database),
          currentUserProvider.overrideWithValue(
            const AuthUser(id: '7', fullName: 'Ментор', role: Role.mentor),
          ),
          isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(_presentKeyOf('Шарипов Р.'));
      await tester.pumpAndSettle();
      final played = recordSounds();
      await tester.tap(_saveButton());
      await tester.pumpAndSettle();

      // Not "saved", but kept: the toast says it will be, the bar says it waits.
      expect(played, [AppSound.warning]);
      expect(find.text(_l10n.journalSaved), findsNothing);
      expect(find.text(_l10n.journalSavedLater), findsOneWidget);
      for (final line in _l10n.journalSaveQueued(2, 2).split(' · ')) {
        expect(find.text(line), findsOneWidget);
      }
      expect(tester.widget<AppButton>(_saveButton()).onPressed, isNull);
      expect(
        await tester.runAsync(() => JournalOutboxStore(database, prefs).load()),
        hasLength(1),
      );
    },
  );

  testWidgets('a refused save says why and keeps the change', (tester) async {
    final repo = _repo()
      ..saveError = const ApiException(
        kind: ApiErrorKind.forbidden,
        statusCode: 403,
      );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_presentKeyOf('Шарипов Р.'));
    await tester.pumpAndSettle();
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(repo.saved, isEmpty);
    expect(find.text(_l10n.journalSaved), findsNothing);
    // The mark is still there and can be sent again.
    expect(tester.widget<AppButton>(_saveButton()).onPressed, isNotNull);
  });

  testWidgets('"all present" marks the rest and keeps Karimova absent', (
    tester,
  ) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();

    // Karimova is already marked, so this is the "rest" variant of the green button.
    await tester.tap(find.text(_l10n.journalRestPresent));
    await tester.pumpAndSettle();

    expect(
      find.text(_l10n.journalChanges(1).split(' · ').first),
      findsOneWidget,
    );
    expect(find.text(_l10n.journalRestPresent), findsNothing);
  });

  testWidgets('a student only reads: no save bar, no chips, no buttons', (
    tester,
  ) async {
    await _pump(tester, _repo(), role: Role.student);
    await tester.pumpAndSettle();

    expect(find.text('Шарипов Р.'), findsOneWidget);
    expect(find.text(_l10n.journalNotMarked), findsOneWidget);
    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    // No "Save", no "All present", no "Mark as held": a student has no buttons here at all.
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('a paused subscription turns editing off', (tester) async {
    await _pump(tester, _repo(), readOnly: true);
    await tester.pumpAndSettle();

    expect(find.text('Шарипов Р.'), findsOneWidget);
    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    expect(_saveButton(), findsNothing);
  });

  testWidgets('the server says "no" (canEdit false): the lesson is read-only', (
    tester,
  ) async {
    final repo = _repo(day: JournalDay.fromJson(sampleDayJson(canEdit: false)));
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    expect(_saveButton(), findsNothing);
  });

  testWidgets('a lesson that has not happened is only shown', (tester) async {
    final repo = _repo(
      day: JournalDay.fromJson(sampleDayJson(lessonDate: '2999-01-10')),
    );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalFutureTitle), findsOneWidget);
    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    expect(_saveButton(), findsNothing);
    expect(find.text(_l10n.journalLessonAhead), findsOneWidget);
  });

  testWidgets('"held" by hand is offered and sent', (tester) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    // The status of the lesson lives in the lesson sheet, opened from the topic row.
    await tester.tap(find.text('Виджеты'));
    await tester.pumpAndSettle();
    expect(find.byType(JournalLessonSheet), findsOneWidget);

    await tester.tap(find.text(_l10n.journalSetHeldByHand));
    await tester.pumpAndSettle();

    expect(repo.heldCalls, [(10, true)]);
  });

  testWidgets('a long name and a big text size do not break the row', (
    tester,
  ) async {
    final json = sampleDayJson(
      students: [
        {
          'studentId': 1,
          'studentName': 'Абдурахмонов-Шарипов Мухаммадраҳим Саидович',
          'entryId': 100,
          'attendanceStatus': 2,
        },
      ],
    );
    await _pump(tester, _repo(day: JournalDay.fromJson(json)), textScale: 1.3);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Абдурахмонов-Шарипов'), findsOneWidget);
  });

  testWidgets(
    'a student reads the comment of their own cell, and cannot change it',
    (tester) async {
      final repo = _repo(day: _dayWithComment());
      await _pump(
        tester,
        repo,
        role: Role.student,
        extra: [selfStudentIdProvider.overrideWithValue(1)],
      );
      await tester.pumpAndSettle();

      // A speech bubble after the name says there is something to read.
      expect(find.byIcon(LucideIcons.messageCircle), findsOneWidget);

      await tester.tap(find.text('Шарипов Р.'));
      await tester.pumpAndSettle();

      expect(find.text('Молодец'), findsOneWidget);
      expect(
        find.text('Изменено: Али Каримов, 27.10.2026 15:25'),
        findsOneWidget,
      );
      expect(_inSheet(find.byType(TextFormField)), findsNothing);

      await tester.tap(find.text(_l10n.journalEntryClose));
      await tester.pumpAndSettle();

      expect(find.text('Молодец'), findsNothing);
      expect(repo.saved, isEmpty);
    },
  );

  testWidgets(
    "a student sees a classmate's mark, but not the mentor's comment about them",
    (tester) async {
      await _pump(
        tester,
        _repo(day: _dayWithComment()),
        role: Role.student,
        extra: [selfStudentIdProvider.overrideWithValue(2)],
      );
      await tester.pumpAndSettle();

      // Sharipov's cell has a comment, but it is not this student's: no bubble, no sheet.
      expect(find.byIcon(LucideIcons.messageCircle), findsNothing);
      await tester.tap(find.text('Шарипов Р.'));
      await tester.pumpAndSettle();
      expect(find.text('Молодец'), findsNothing);
      expect(find.text(_l10n.journalEntryClose), findsNothing);

      // The mark itself is there, as a badge: keys would look pressable.
      expect(find.byType(StatusKey), findsNothing);
      expect(find.byType(JournalStatusBadge), findsNWidgets(2));
      expect(find.text(_l10n.attendancePresent), findsOneWidget);

      // Their own row is picked out, a classmate's absence is not a red row for them.
      JournalStudentRow rowOf(String name) => tester.widget(
        find.ancestor(
          of: find.text(name),
          matching: find.byType(JournalStudentRow),
        ),
      );
      expect(rowOf('Каримова М.').own, isTrue);
      expect(rowOf('Шарипов Р.').own, isFalse);
    },
  );

  testWidgets("in the grades view a classmate's absence is not a red name", (
    tester,
  ) async {
    await _pump(
      tester,
      _repo(day: _dayWithComment()),
      role: Role.student,
      extra: [selfStudentIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.journalModeGrades(10)));
    await tester.pumpAndSettle();

    final karimova = tester.widget<JournalStudentNameStatus>(
      find.ancestor(
        of: find.text('Каримова М.'),
        matching: find.byType(JournalStudentNameStatus),
      ),
    );
    expect(karimova.markAbsence, isFalse);
    expect(find.byType(JournalStatusBadge), findsNothing);
  });

  testWidgets('a student does not see "not held": that is staff bookkeeping', (
    tester,
  ) async {
    await _pump(tester, _repo(), role: Role.student);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalNotHeld), findsNothing);
  });

  testWidgets('a mentor still sees "not held" on a past lesson', (
    tester,
  ) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalNotHeld), findsOneWidget);
  });

  testWidgets('two students with the same short name keep their full names', (
    tester,
  ) async {
    final day = JournalDay.fromJson(
      sampleDayJson(
        students: [
          {'studentId': 1, 'studentName': 'Каримова Мадина', 'entryId': 100},
          {'studentId': 2, 'studentName': 'Каримова Малика', 'entryId': 101},
          {'studentId': 3, 'studentName': 'Шарипов Рустам', 'entryId': 102},
        ],
      ),
    );
    await _pump(tester, _repo(day: day));
    await tester.pumpAndSettle();

    expect(find.text('Каримова Мадина'), findsOneWidget);
    expect(find.text('Каримова Малика'), findsOneWidget);
    expect(find.text('Каримова М.'), findsNothing);
    expect(find.text('Шарипов Р.'), findsOneWidget);
  });

  testWidgets('a student sees no "2/2": the marked count is the mentor\'s', (
    tester,
  ) async {
    await _pump(
      tester,
      _repo(day: _dayWithComment()),
      role: Role.student,
      extra: [selfStudentIdProvider.overrideWithValue(1)],
    );
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsNothing);
  });

  testWidgets('a mentor still sees the marked count', (tester) async {
    await _pump(tester, _repo(day: _dayWithComment()));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
  });

  testWidgets(
    'in the grades view a student sees no grade as a dash, not a tile',
    (tester) async {
      await _pump(
        tester,
        _repo(day: _dayWithComment()),
        role: Role.student,
        extra: [selfStudentIdProvider.overrideWithValue(1)],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.journalModeGrades(10)));
      await tester.pumpAndSettle();

      // Sharipov has 8: a tile; Karimova has none: a plain dash.
      expect(find.byType(GradeTile), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    },
  );

  testWidgets('a student without a comment has nothing to open', (
    tester,
  ) async {
    await _pump(tester, _repo(), role: Role.student);
    await tester.pumpAndSettle();

    expect(find.byIcon(LucideIcons.messageCircle), findsNothing);
    await tester.tap(find.text('Шарипов Р.'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalEntryClose), findsNothing);
  });

  testWidgets(
    'a grade picked in the student sheet goes to the draft and is saved with it',
    (tester) async {
      final repo = _repo(day: _dayWithComment());
      await _pump(tester, repo);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Шарипов Р.'));
      await tester.pumpAndSettle();
      expect(find.byType(JournalStudentSheet), findsOneWidget);
      // "1 of 2": only the students with a cell are stepped through.
      expect(
        _inStudentSheet(
          find.textContaining(_l10n.journalStudentPosition(1, 2)),
        ),
        findsOneWidget,
      );

      await tester.tap(_inStudentSheet(find.widgetWithText(AppButton, '9')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.journalBackToJournal));
      await tester.pumpAndSettle();

      await tester.tap(_saveButton());
      await tester.pumpAndSettle();

      final (lessonId, update) = repo.saved.single;
      expect(lessonId, 10);
      expect(update.toJson(), {
        'entries': [
          {'entryId': 100, 'grade': 9.0},
        ],
      });
    },
  );

  testWidgets('"Next student" steps to the next cell in the sheet', (
    tester,
  ) async {
    await _pump(tester, _repo(day: _dayWithComment()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Шарипов Р.'));
    await tester.pumpAndSettle();
    await tester.tap(
      _inStudentSheet(find.widgetWithText(AppButton, _l10n.journalNextStudent)),
    );
    await tester.pumpAndSettle();

    expect(_inStudentSheet(find.text('Каримова Мадина')), findsOneWidget);
    // Karimova is absent: no grade to put, only the comment.
    expect(
      _inStudentSheet(find.text(_l10n.journalGradeAbsentNote)),
      findsOneWidget,
    );
  });

  testWidgets('the topic and homework are typed in the lesson sheet only', (
    tester,
  ) async {
    final repo = _repo(
      day: JournalDay.fromJson(sampleDayJson()..['topic'] = null),
    );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    // No field is open on the day: an "attention" row asks to fill them in.
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text(_l10n.journalTopicMissingTitle));
    await tester.pumpAndSettle();

    final sheet = find.byType(JournalLessonSheet);
    expect(sheet, findsOneWidget);
    final fields = find.descendant(
      of: sheet,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(0), 'Циклы');
    await tester.enterText(fields.at(1), 'Задачи 1–5');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(AppButton, _l10n.journalEntrySave),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(JournalLessonSheet), findsNothing);
    final (_, update) = repo.saved.single;
    expect(update.toJson(), {'topic': 'Циклы', 'homework': 'Задачи 1–5'});
  });

  testWidgets('"Grades" on the summary puts the grade stepper in the rows', (
    tester,
  ) async {
    await _pump(tester, _repo(day: _dayWithComment()));
    await tester.pumpAndSettle();

    expect(find.byType(GradeStepper), findsNothing);
    await tester.tap(find.text(_l10n.journalModeGrades(10)));
    await tester.pumpAndSettle();

    // Sharipov is at the lesson; Karimova is absent, so her row says why there is no grade.
    expect(find.byType(GradeStepper), findsOneWidget);
    expect(find.text(_l10n.journalGradeAbsentShort), findsOneWidget);
    expect(find.byType(StatusKeyRow), findsNothing);
  });

  testWidgets('a grade stepped on the row is saved with the lesson', (
    tester,
  ) async {
    final repo = _repo(day: _dayWithComment());
    await _pump(tester, repo);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.journalModeGrades(10)));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(_l10n.stepperIncrease));
    await tester.pumpAndSettle();
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    final (_, update) = repo.saved.single;
    expect(update.toJson(), {
      'entries': [
        {'entryId': 100, 'grade': 9.0},
      ],
    });
  });

  testWidgets('changing the lesson type always asks first', (tester) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Виджеты'));
    await tester.pumpAndSettle();

    // No grades on the lesson: it still asks, without the word about a reset.
    final exam = find.textContaining('${_l10n.lessonTypeExam} · 0–100');
    await tester.tap(exam);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalSwitchExamTitle), findsOneWidget);
    expect(find.text(_l10n.journalSwitchScaleEmpty(10, 100)), findsOneWidget);

    await tester.tap(find.text(_l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalSwitchExamTitle), findsNothing);

    await tester.tap(exam);
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.journalSwitchConfirm));
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalSwitchExamTitle), findsNothing);
    expect(find.byType(JournalLessonSheet), findsOneWidget);
  });
}
