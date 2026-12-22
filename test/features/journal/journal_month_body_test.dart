import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/sound/app_sound.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_header_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_label_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_table.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_skeleton.dart';
import 'package:nizom_crm_mobile/features/student/presentation/providers/student_providers.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_key.dart';

import '../../support/record_sounds.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// The month view of the journal on a 360 dp wide phone, without the app bar. Returns the
/// container, so a test can read what the view switch would show.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeJournalRepository repo, {
  Role role = Role.mentor,
  bool readOnly = false,
  double textScale = 1,
  int? selfId,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1200);
  addTearDown(tester.view.reset);

  final container = ProviderContainer(
    overrides: [
      journalRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWithValue(role),
      isReadOnlyProvider.overrideWithValue(readOnly),
      if (selfId != null) selfStudentIdProvider.overrideWithValue(selfId),
    ],
  );
  addTearDown(container.dispose);
  // The screen watches the navigation state all the time; here a listener does it.
  container.listen(journalNavProvider(1), (_, _) {});

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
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
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
            child: JournalMonthBody(groupId: 1),
          ),
        ),
      ),
    ),
  );
  return container;
}

FakeJournalRepository _repo({Map<String, dynamic>? json}) =>
    FakeJournalRepository(
      monthGrid: JournalMonthGrid.fromJson(json ?? sampleMonthJson()),
    );

/// The square of a student (1 Sharipov, 2 Karimova) at a lesson (10 regular, 11 exam).
Finder _cell(int studentId, int lessonId) =>
    find.byKey(ValueKey((studentId, lessonId)));

Finder _saveButton() => find.widgetWithText(AppButton, _l10n.journalEntrySave);

/// Whether the square reacts to a tap.
bool _isTappable(WidgetTester tester, Finder cell) {
  final ink = find.descendant(of: cell, matching: find.byType(InkWell));
  return tester.widget<InkWell>(ink).onTap != null;
}

/// An attendance key of the cell sheet.
Finder _statusKey(AttendanceStatus status) => find.descendant(
  of: find.byType(JournalEntrySheet),
  matching: find.byWidgetPredicate(
    (widget) => widget is StatusKey && widget.status == status,
  ),
);

/// The key of a grade 0..10 in the sheet.
Finder _gradeKey(int grade) => find.descendant(
  of: find.byType(JournalEntrySheet),
  matching: find.widgetWithText(AppButton, '$grade'),
);

void main() {
  testWidgets('shows the skeleton while loading, then the table', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = _repo()..gridGate = gate;
    await _pump(tester, repo);
    await tester.pump();
    await tester.pump();

    expect(find.byType(JournalMonthSkeleton), findsOneWidget);
    expect(find.text('Шарипов'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(JournalMonthSkeleton), findsNothing);
    expect(find.text('Шарипов'), findsOneWidget);
    expect(find.text('Каримова'), findsOneWidget);
    expect(find.text('Назаров'), findsOneWidget);
    expect(find.text(_l10n.journalColAttendance.toUpperCase()), findsOneWidget);
  });

  testWidgets('the last column is the attendance, in "Grades" the points', (
    tester,
  ) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();

    List<String> totals() => tester
        .widgetList<JournalGridLabelCell>(find.byType(JournalGridLabelCell))
        .where((cell) => cell.kind == JournalGridLabelKind.total)
        .map((cell) => cell.text)
        .toList();

    expect(totals(), ['100%', '0%', '—']);
    expect(find.text(_l10n.journalLegendPresent), findsOneWidget);

    await tester.tap(find.text(_l10n.journalGrades));
    await tester.pumpAndSettle();

    expect(totals(), ['10', '0', '0']);
    // The grade is on the plate of the lesson it belongs to.
    expect(
      find.descendant(of: _cell(1, 10), matching: find.text('8')),
      findsOneWidget,
    );
    // A student without cells keeps his place; the legend explains the exam of the month.
    expect(_cell(3, 10), findsOneWidget);
    expect(find.text(_l10n.journalLegendNoGrade), findsOneWidget);
    expect(find.textContaining('0–100'), findsOneWidget);
  });

  testWidgets('a failed load shows the error, "Retry" loads again', (
    tester,
  ) async {
    final repo = _repo()
      ..getError = const ApiException(kind: ApiErrorKind.noConnection);
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsOneWidget);

    repo.getError = null;
    await tester.tap(find.text(_l10n.retry));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsNothing);
    expect(find.text('Шарипов'), findsOneWidget);
  });

  testWidgets('a month the server has nothing for shows the empty state', (
    tester,
  ) async {
    final repo = FakeJournalRepository();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text(_l10n.journalNoLessons), findsOneWidget);
  });

  testWidgets(
    'a mentor changes attendance in the sheet and it is saved at once',
    (tester) async {
      final repo = _repo();
      await _pump(tester, repo);
      await tester.pumpAndSettle();

      await tester.tap(_cell(1, 10));
      await tester.pumpAndSettle();

      // Who it is, which lesson, and who touched the cell last.
      final weekday = Weekday.monday.shortLabel(_l10n);
      expect(find.text('Шарипов Рустам'), findsOneWidget);
      expect(
        find.text(
          '$weekday, ${formatDayMonthShort(_l10n, DateTime(2000, 1, 10))}',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Изменено: Али Каримов, 27.10.2026 15:25'),
        findsOneWidget,
      );

      await tester.tap(_statusKey(AttendanceStatus.late));
      await tester.pumpAndSettle();
      await tester.tap(_saveButton());
      await tester.pumpAndSettle();

      // Only the attendance went out: the grade and the comment were left alone.
      expect(repo.savedEntries, hasLength(1));
      expect(repo.savedEntries.single.entryId, 100);
      expect(repo.savedEntries.single.toBody(), {'attendanceStatus': 2});
      expect(find.byType(JournalEntrySheet), findsNothing);
      expect(find.text(_l10n.journalSaved), findsOneWidget);
      // The table was loaded again, so it shows what the server has.
      expect(repo.gridLoads, 2);
    },
  );

  testWidgets('"absent" clears the grade and the bonus of the cell', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();
    await tester.tap(_statusKey(AttendanceStatus.absent));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalGradeAbsentNote), findsOneWidget);
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(repo.savedEntries.single.toBody(), {
      'grade': 0.0,
      'bonusPoints': 0.0,
      'attendanceStatus': 1,
    });
  });

  testWidgets('a cell that is not marked gets a grade once it is marked', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_cell(2, 11));
    await tester.pumpAndSettle();

    // Not marked: no grade yet, only the comment.
    final first = find.textContaining(
      _l10n.journalGradeNeedsAttendance.substring(1),
    );
    expect(first, findsOneWidget);

    await tester.tap(_statusKey(AttendanceStatus.present));
    await tester.pumpAndSettle();
    expect(first, findsNothing);

    // The first field is the grade; an exam goes up to 100.
    await tester.enterText(find.byType(TextFormField).first, '95');
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(repo.savedEntries.single.entryId, 103);
    expect(repo.savedEntries.single.toBody(), {
      'grade': 95.0,
      'attendanceStatus': 0,
    });
  });

  testWidgets('a regular lesson offers keys up to 10 only', (tester) async {
    await _pump(tester, _repo());
    await tester.pumpAndSettle();

    // Lesson 10 is a regular one.
    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();

    expect(_gradeKey(10), findsOneWidget);
    expect(_gradeKey(11), findsNothing);
  });

  testWidgets('without a change "Save" is off and says so', (tester) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(AppButton, _l10n.journalNoChanges);
    expect(tester.widget<AppButton>(button).onPressed, isNull);

    await tester.tap(find.widgetWithText(AppButton, _l10n.cancel));
    await tester.pumpAndSettle();

    expect(repo.savedEntries, isEmpty);
    expect(find.byType(JournalEntrySheet), findsNothing);
  });

  testWidgets('a refused save says why and keeps the sheet open', (
    tester,
  ) async {
    const error = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);
    final repo = _repo()..saveError = error;
    final played = recordSounds();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();
    await tester.tap(_statusKey(AttendanceStatus.late));
    await tester.pumpAndSettle();
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(repo.savedEntries, isEmpty);
    expect(find.byType(JournalEntrySheet), findsOneWidget);
    expect(find.text(errorMessage(_l10n, error)), findsOneWidget);
    expect(find.text(_l10n.journalSaved), findsNothing);
    expect(played.last, AppSound.error);

    // The mentor can try again once the reason is gone.
    repo.saveError = null;
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();
    expect(repo.savedEntries, hasLength(1));
    expect(find.byType(JournalEntrySheet), findsNothing);
    expect(played.last, AppSound.success);
  });

  testWidgets('the last student marked in the table finishes the lesson', (
    tester,
  ) async {
    final grid = JournalMonthGrid.fromJson(sampleMonthJson());
    final played = recordSounds();
    await _pump(
      tester,
      FakeJournalRepository(monthGrid: markedInLesson11(grid, studentId: 2)),
    );
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 11));
    await tester.pumpAndSettle();
    await tester.tap(_statusKey(AttendanceStatus.present));
    await tester.pumpAndSettle();
    await tester.tap(_saveButton());
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalSaved), findsOneWidget);
    expect(played.last, AppSound.lesson);
  });

  testWidgets('the table stays on screen while it reloads after a save', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();
    await tester.tap(_statusKey(AttendanceStatus.late));
    await tester.pumpAndSettle();

    repo.gridGate = Completer<void>();
    await tester.tap(_saveButton());
    await tester.pump();
    await tester.pump();

    // The sheet waits for the new table; the old one is not replaced by a skeleton.
    expect(find.byType(JournalMonthSkeleton), findsNothing);
    expect(find.byType(JournalGridTable), findsOneWidget);
    expect(find.byType(JournalEntrySheet), findsOneWidget);

    repo.gridGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(JournalEntrySheet), findsNothing);
    expect(find.byType(JournalGridTable), findsOneWidget);
  });

  testWidgets('a student only reads: the comment is there, nothing to change', (
    tester,
  ) async {
    final repo = _repo();
    await _pump(tester, repo, role: Role.student, selfId: 1);
    await tester.pumpAndSettle();

    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();

    expect(find.byType(JournalEntryReadView), findsOneWidget);
    expect(find.text('Молодец'), findsOneWidget);
    expect(find.text(_l10n.journalEntrySave), findsNothing);
    expect(find.byType(TextFormField), findsNothing);

    await tester.tap(find.text(_l10n.journalEntryClose));
    await tester.pumpAndSettle();
    expect(find.byType(JournalEntrySheet), findsNothing);
    expect(repo.savedEntries, isEmpty);
  });

  testWidgets(
    'a cell that cannot be changed opens only when there is something to read',
    (tester) async {
      await _pump(tester, _repo(json: sampleMonthJson(canEdit: false)));
      await tester.pumpAndSettle();

      // Marked (present, absent): has something to show. Not marked and no comment: nothing.
      expect(_isTappable(tester, _cell(1, 10)), isTrue);
      expect(_isTappable(tester, _cell(2, 10)), isTrue);
      expect(_isTappable(tester, _cell(1, 11)), isFalse);
      expect(_isTappable(tester, _cell(2, 11)), isFalse);
    },
  );

  testWidgets(
    'a student opens only their own cells and sees no staff bookkeeping',
    (tester) async {
      await _pump(tester, _repo(), role: Role.student, selfId: 2);
      await tester.pumpAndSettle();

      // Karimova's own marked cell opens; Sharipov's, with the mentor's comment, does not.
      expect(_isTappable(tester, _cell(2, 10)), isTrue);
      expect(_isTappable(tester, _cell(1, 10)), isFalse);

      // Her row is tinted in both parts of the table, and no "not held" dot on the dates.
      final own = tester
          .widgetList<JournalGridRow>(find.byType(JournalGridRow))
          .where((row) => row.own);
      expect(own, hasLength(2));
      final headers = tester.widgetList<JournalGridHeaderCell>(
        find.byType(JournalGridHeaderCell),
      );
      expect(headers.every((cell) => !cell.showNotHeld), isTrue);
    },
  );

  testWidgets(
    'red attendance: every low row for a mentor, only her own for a student',
    (tester) async {
      // Karimova was absent at the only held lesson: 0 %.
      bool karimovaAlert() => tester
          .widgetList<JournalGridLabelCell>(find.byType(JournalGridLabelCell))
          .singleWhere(
            (cell) =>
                cell.kind == JournalGridLabelKind.total && cell.text == '0%',
          )
          .alert;

      await _pump(tester, _repo());
      await tester.pumpAndSettle();
      expect(karimovaAlert(), isTrue);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _repo(), role: Role.student, selfId: 1);
      await tester.pumpAndSettle();
      expect(karimovaAlert(), isFalse);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _repo(), role: Role.student, selfId: 2);
      await tester.pumpAndSettle();
      expect(karimovaAlert(), isTrue);
    },
  );

  testWidgets(
    'a lesson to come: a lock for the mentor, an empty cell for a student',
    (tester) async {
      final json = sampleMonthJson(secondLessonDate: '2999-01-12');
      // A note on Sharipov's own future cell must not make the empty place a button.
      final sharipov = (json['progresses'] as List).first as Map;
      final entries = sharipov['studentEntries'] as List;
      entries[1] = <String, Object?>{
        ...entries[1] as Map,
        'comment': 'Подготовиться',
      };
      Finder lock() => find.descendant(
        of: _cell(1, 11),
        matching: find.byIcon(LucideIcons.lock),
      );

      await _pump(tester, _repo(json: json));
      await tester.pumpAndSettle();
      expect(lock(), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, _repo(json: json), role: Role.student, selfId: 1);
      await tester.pumpAndSettle();
      expect(lock(), findsNothing);
      expect(_cell(1, 11), findsOneWidget);
      expect(
        find.descendant(of: _cell(1, 11), matching: find.byType(InkWell)),
        findsNothing,
      );
    },
  );

  testWidgets('a paused subscription turns editing off, reading stays', (
    tester,
  ) async {
    await _pump(tester, _repo(), readOnly: true);
    await tester.pumpAndSettle();

    expect(_isTappable(tester, _cell(1, 11)), isFalse);
    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();

    expect(find.byType(JournalEntryReadView), findsOneWidget);
    expect(find.text(_l10n.journalEntrySave), findsNothing);
  });

  testWidgets('the server says "no" (canEdit false): the cell is read-only', (
    tester,
  ) async {
    await _pump(tester, _repo(json: sampleMonthJson(canEdit: false)));
    await tester.pumpAndSettle();

    expect(_isTappable(tester, _cell(1, 11)), isFalse);
    await tester.tap(_cell(1, 10));
    await tester.pumpAndSettle();
    expect(find.byType(JournalEntryReadView), findsOneWidget);
  });

  testWidgets('a lesson that has not happened is only shown', (tester) async {
    final repo = _repo(json: sampleMonthJson(secondLessonDate: '2999-01-12'));
    await _pump(tester, repo);
    await tester.pumpAndSettle();

    // The mentor may edit lesson 10, but not the one in the future.
    expect(_isTappable(tester, _cell(1, 10)), isTrue);
    expect(_isTappable(tester, _cell(1, 11)), isFalse);
    expect(_isTappable(tester, _cell(2, 11)), isFalse);
  });

  testWidgets('a tap on a date opens that lesson as a day', (tester) async {
    final container = await _pump(tester, _repo());
    await tester.pumpAndSettle();

    container
        .read(journalNavProvider(1).notifier)
        .selectView(JournalView.month);
    await tester.tap(find.byType(JournalGridHeaderCell).last);
    await tester.pumpAndSettle();

    final state = container.read(journalNavProvider(1));
    expect(state.view, JournalView.day);
    expect(state.lessonId, 11);
  });

  testWidgets(
    'a long name, many lessons and a big text size do not break the table',
    (tester) async {
      final json = sampleMonthJson();
      final students = json['progresses'] as List<Object?>;
      (students.first as Map<String, dynamic>)['studentName'] =
          'Абдурахмонов-Шарипов Мухаммадраҳим Саидович';
      final lessons = json['lessons'] as List<Object?>;
      for (var i = 0; i < 12; i++) {
        lessons.add({
          'id': 20 + i,
          'lessonDate': '2000-01-${15 + i}',
          'dayOfWeek': 1,
          'lessonType': 0,
          'status': 0,
          'canEdit': true,
          'canSetHeld': true,
        });
      }
      await _pump(tester, _repo(json: json), textScale: 1.3);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(JournalGridTable), findsOneWidget);
      // Twelve more columns do not fit: the table scrolls sideways, the names stay in place.
      expect(find.byType(JournalGridHeaderCell), findsNWidgets(14));
      expect(find.text('Абдурахмонов-Шарипов'), findsOneWidget);
    },
  );
}
