import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_outbox_store.dart';
import 'package:nizom_crm_mobile/core/settings/settings_controller.dart';
import 'package:nizom_crm_mobile/core/network/connectivity_provider.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_skeleton.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_save_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_student_row.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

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

Finder _saveButton(String label) => find.widgetWithText(AppButton, label);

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
      final label = _l10n.journalSave(1, 2);
      expect(_saveButton(label), findsOneWidget);
      expect(tester.widget<AppButton>(_saveButton(label)).onPressed, isNull);
    },
  );

  testWidgets('a tap on the chip marks the student, "Save" sends it', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    // Sharipov is "not marked": his "present" key marks him.
    await tester.tap(_presentKeyOf('Шарипов Р.'));
    await tester.pumpAndSettle();

    final label = _l10n.journalSave(2, 2);
    expect(_saveButton(label), findsOneWidget);
    expect(tester.widget<AppButton>(_saveButton(label)).onPressed, isNotNull);

    await tester.tap(_saveButton(label));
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
  });

  testWidgets(
    'without a connection the save waits in the queue, the button says so',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = _repo()
        ..saveError = const ApiException(kind: ApiErrorKind.noConnection);
      await _pump(
        tester,
        repo,
        extra: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserProvider.overrideWithValue(
            const AuthUser(id: '7', fullName: 'Ментор', role: Role.mentor),
          ),
          isOnlineProvider.overrideWith((ref) => const Stream<bool>.empty()),
        ],
      );
      await tester.pumpAndSettle();

      await tester.tap(_presentKeyOf('Шарипов Р.'));
      await tester.pumpAndSettle();
      await tester.tap(_saveButton(_l10n.journalSave(2, 2)));
      await tester.pumpAndSettle();

      // Not "saved", but kept: the toast says it will be, the button says it waits.
      expect(find.text(_l10n.journalSaved), findsNothing);
      expect(find.text(_l10n.journalSavedLater), findsOneWidget);
      final queued = _saveButton(_l10n.journalSaveQueued(2, 2));
      expect(queued, findsOneWidget);
      expect(tester.widget<AppButton>(queued).onPressed, isNull);
      expect(JournalOutboxStore(prefs).load(), hasLength(1));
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
    await tester.tap(_saveButton(_l10n.journalSave(2, 2)));
    await tester.pumpAndSettle();

    expect(repo.saved, isEmpty);
    expect(find.text(_l10n.journalSaved), findsNothing);
    // The mark is still there and can be sent again.
    expect(
      tester.widget<AppButton>(_saveButton(_l10n.journalSave(2, 2))).onPressed,
      isNotNull,
    );
  });

  testWidgets('"all present" marks the rest and keeps Karimova absent', (
    tester,
  ) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();

    // Karimova is already marked, so this is the "rest" variant of the button.
    await tester.tap(find.text(_l10n.journalMarkRestPresent));
    await tester.pumpAndSettle();

    expect(_saveButton(_l10n.journalSave(2, 2)), findsOneWidget);
    expect(find.text(_l10n.journalMarkRestPresent), findsNothing);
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
    expect(_saveButton(_l10n.journalSave(1, 2)), findsNothing);
  });

  testWidgets('the server says "no" (canEdit false): the lesson is read-only', (
    tester,
  ) async {
    final repo = _repo(day: JournalDay.fromJson(sampleDayJson(canEdit: false)));
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    expect(_saveButton(_l10n.journalSave(1, 2)), findsNothing);
  });

  testWidgets('a lesson that has not happened is only shown', (tester) async {
    final repo = _repo(
      day: JournalDay.fromJson(sampleDayJson(lessonDate: '2999-01-10')),
    );
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalFutureLesson), findsOneWidget);
    expect(find.text(_l10n.attendanceUnmarked), findsNothing);
    expect(_saveButton(_l10n.journalSave(1, 2)), findsNothing);
    expect(find.text(_l10n.journalSetHeld), findsNothing);
  });

  testWidgets('"held" by hand is offered and sent', (tester) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n.journalSetHeld));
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

  testWidgets('a student reads the comment of a cell, and cannot change it', (
    tester,
  ) async {
    final repo = _repo(day: _dayWithComment());
    await _pump(tester, repo, role: Role.student);
    await tester.pumpAndSettle();

    // A speech bubble after the name says there is something to read.
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);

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
  });

  testWidgets('a student without a comment has nothing to open', (
    tester,
  ) async {
    await _pump(tester, _repo(), role: Role.student);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
    await tester.tap(find.text('Шарипов Р.'));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalEntryClose), findsNothing);
  });

  testWidgets(
    'a grade typed in the cell sheet goes to the draft and is saved with it',
    (tester) async {
      final repo = _repo(day: _dayWithComment());
      await _pump(tester, repo);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Шарипов Р.'));
      await tester.pumpAndSettle();
      // The attendance stays on the keys of the row: the day sheet has no picker of its own.
      expect(_inSheet(find.text(_l10n.journalEntryAttendance)), findsNothing);

      await tester.enterText(_inSheet(find.byType(TextFormField)).first, '9');
      await tester.tap(find.widgetWithText(AppButton, _l10n.journalEntryDone));
      await tester.pumpAndSettle();

      await tester.tap(_saveButton(_l10n.journalSave(2, 2)));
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
}
