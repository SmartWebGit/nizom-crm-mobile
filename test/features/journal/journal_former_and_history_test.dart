import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/student_membership.dart';
import 'package:nizom_crm_mobile/core/network/dio_client.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/widgets/audit_history_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_day.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_audit_line.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_former_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_label_cell.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_grid_row.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_window_note.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_body.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_more_button.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import '../../support/test_app.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// [child] with the journal of [repo]; what the change history asked for comes back.
Future<FakeHttpAdapter> _pump(
  WidgetTester tester,
  Widget child,
  FakeJournalRepository repo, {
  Role role = Role.manager,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 1400);
  addTearDown(tester.view.reset);
  final adapter = FakeHttpAdapter(
    (_) async => jsonBody({
      'statusCode': 200,
      'data': <Object>[],
      'pageNumber': 1,
      'pageSize': 20,
      'totalPages': 0,
      'totalRecords': 0,
    }),
  );
  await pumpApp(
    tester,
    SingleChildScrollView(child: child),
    overrides: [
      dioProvider.overrideWithValue(fakeDio(adapter)),
      journalRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWithValue(role),
      isReadOnlyProvider.overrideWithValue(false),
    ],
  );
  return adapter;
}

FakeJournalRepository _month(Map<String, dynamic> json) =>
    FakeJournalRepository(monthGrid: JournalMonthGrid.fromJson(json));

/// The month table with a stamp on the cell of Sharipov at lesson 10.
Map<String, dynamic> _stampedMonth() {
  final json = sampleMonthJson();
  final rows = json['progresses'] as List<Object?>;
  final cells =
      (rows.first! as Map<String, Object?>)['studentEntries']! as List<Object?>;
  cells[0] = {...cells[0]! as Map<String, Object?>, 'audit': sampleAuditJson()};
  return json;
}

FakeJournalRepository _day({
  bool canSetHeld = true,
  bool canEdit = true,
  int status = 0,
}) => FakeJournalRepository(
  lessons: [sampleLesson(canSetHeld: canSetHeld)],
  day: JournalDay.fromJson(
    sampleDayJson(canSetHeld: canSetHeld, canEdit: canEdit, status: status),
  ),
);

Finder _cell(int studentId, int lessonId) =>
    find.byKey(ValueKey((studentId, lessonId)));

void main() {
  group('students who are not in the group any more', () {
    test('are read apart from the class', () {
      final grid = JournalMonthGrid.fromJson(formerMonthJson());

      expect([for (final s in grid.currentStudents) s.studentId], [1, 3]);
      final former = grid.formerStudents.single;
      expect(former.studentId, 2);
      expect(former.membership, StudentMembership.left);
      expect(former.leftDate, DateTime(2026, 11, 12));
    });

    test('an unknown or missing state is an ordinary student', () {
      expect(StudentMembership.fromValue(null), StudentMembership.studying);
      expect(StudentMembership.fromValue(9), StudentMembership.studying);
      expect(StudentMembership.fromValue(3), StudentMembership.transferred);
      expect(
        JournalMonthGrid.fromJson(sampleMonthJson()).formerStudents,
        isEmpty,
      );
    });

    test('do not hold back "the last one is marked"', () {
      // Sharipov is the only one of the class with an empty cell in lesson 11.
      final grid = JournalMonthGrid.fromJson(formerMonthJson());
      expect(grid.isLastUnmarked(lessonId: 11, studentId: 1), isTrue);
    });

    testWidgets('go under the class, with what happened and when', (
      tester,
    ) async {
      await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(formerMonthJson()),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(_l10n.journalFormerTitle(1)), findsOneWidget);
      expect(find.text('Ушёл · 12\u00A0нояб'), findsOneWidget);

      double top(Finder finder) => tester.getTopLeft(finder).dy;
      final divider = top(find.text(_l10n.journalFormerTitle(1)));
      final gone = find.byType(JournalGridFormerCell);
      expect(top(gone), greaterThan(divider));
      for (final cell in find.byType(JournalGridLabelCell).evaluate()) {
        final label = cell.widget as JournalGridLabelCell;
        if (label.kind != JournalGridLabelKind.name) continue;
        expect(top(find.byWidget(label)), lessThan(divider));
      }
      // The marks stay next to the name, one divider row in each part of the table.
      expect(
        tester.getCenter(_cell(2, 10)).dy,
        moreOrLessEquals(tester.getCenter(gone).dy, epsilon: 1),
      );
      expect(
        tester
            .widgetList<JournalGridRow>(find.byType(JournalGridRow))
            .where((row) => row.divider),
        hasLength(2),
      );
    });

    testWidgets('are not alarmed about: nobody to talk to in this group', (
      tester,
    ) async {
      // Karimova missed the only held lesson: 0 %, red while she is in the group.
      await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(formerMonthJson()),
      );
      final total = tester
          .widgetList<JournalGridLabelCell>(find.byType(JournalGridLabelCell))
          .singleWhere(
            (cell) =>
                cell.kind == JournalGridLabelKind.total && cell.text == '0%',
          );
      expect(total.alert, isFalse);
    });
  });

  group('a mentor after the 7 days', () {
    testWidgets('sees on the day that the lesson will not count', (
      tester,
    ) async {
      await _pump(
        tester,
        const JournalDayBody(groupId: 1),
        _day(canSetHeld: false),
        role: Role.mentor,
      );
      expect(find.byType(JournalHeldWindowNote), findsOneWidget);
      expect(find.text(_l10n.journalHeldWindowNote), findsOneWidget);
    });

    testWidgets('no note while there is time, on a held lesson, for staff', (
      tester,
    ) async {
      for (final (repo, role) in [
        (_day(), Role.mentor),
        (_day(canSetHeld: false, status: 1), Role.mentor),
        (_day(canSetHeld: false, canEdit: false), Role.mentor),
        (_day(canSetHeld: false), Role.manager),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, const JournalDayBody(groupId: 1), repo, role: role);
        expect(find.byType(JournalHeldWindowNote), findsNothing);
      }
    });

    testWidgets('sees it in the sheet of a cell too', (tester) async {
      final json = sampleMonthJson();
      json['lessons'] = [
        for (final lesson in json['lessons'] as List<Map<String, Object?>>)
          {...lesson, 'canSetHeld': lesson['id'] == 10},
      ];
      await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(json),
        role: Role.mentor,
      );
      // Lesson 10 is held, lesson 11 is not and its time is over.
      await tester.tap(_cell(1, 10));
      await tester.pumpAndSettle();
      expect(find.byType(JournalHeldWindowNote), findsNothing);
      Navigator.of(tester.element(find.byType(JournalEntrySheet))).pop();
      await tester.pumpAndSettle();

      await tester.tap(_cell(1, 11));
      await tester.pumpAndSettle();
      expect(find.byType(JournalHeldWindowNote), findsOneWidget);
    });
  });

  test('the stamp of a cell nobody has touched is not shown', () {
    JournalStudentEntry cell(Map<String, Object?> json) =>
        JournalStudentEntry.fromJson({
          'studentId': 1,
          'entryId': 100,
          'audit': sampleAuditJson(),
          ...json,
        });
    expect(cell({}).lastChange, isNull);
    expect(cell({'grade': 0, 'bonusPoints': 0}).lastChange, isNull);
    expect(cell({'attendanceStatus': 1}).lastChange, isNotNull);
    expect(cell({'grade': 7}).lastChange, isNotNull);
    expect(cell({'bonusPoints': 2}).lastChange, isNotNull);
    expect(cell({'comment': 'Заболел'}).lastChange, isNotNull);
  });

  group('the change history', () {
    /// Whether the line under the name reads as a button to a screen reader.
    bool isLink(WidgetTester tester) => tester
        .getSemantics(find.byType(JournalAuditLine))
        .flagsCollection
        .isButton;

    testWidgets('a cell: the stamp opens it, the sheet closes first', (
      tester,
    ) async {
      final adapter = await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(_stampedMonth()),
      );
      await tester.tap(_cell(1, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(JournalAuditLine));
      await tester.pumpAndSettle();

      expect(find.byType(JournalEntrySheet), findsNothing);
      expect(find.byType(AuditHistorySheet), findsOneWidget);
      expect(adapter.requests.single.path, '/Audit/JournalEntry/100');
    });

    testWidgets('a mentor reads the stamp, it leads nowhere', (tester) async {
      final semantics = tester.ensureSemantics();
      final adapter = await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(_stampedMonth()),
        role: Role.mentor,
      );
      await tester.tap(_cell(1, 10));
      await tester.pumpAndSettle();
      expect(isLink(tester), isFalse);

      await tester.tap(find.byType(JournalAuditLine));
      await tester.pumpAndSettle();
      expect(find.byType(JournalEntrySheet), findsOneWidget);
      expect(adapter.requests, isEmpty);
      semantics.dispose();
    });

    testWidgets('something typed: the link is off, the text would be lost', (
      tester,
    ) async {
      final adapter = await _pump(
        tester,
        const JournalMonthBody(groupId: 1),
        _month(_stampedMonth()),
      );
      await tester.tap(_cell(1, 10));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'Опоздал');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(JournalAuditLine), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(JournalEntrySheet), findsOneWidget);
      expect(adapter.requests, isEmpty);
    });

    testWidgets('a lesson: in "⋯" of the day, for Manager only', (
      tester,
    ) async {
      // The day on screen keeps the lesson loaded, as in the app.
      const screen = Column(
        children: [JournalMoreButton(groupId: 1), JournalDayBody(groupId: 1)],
      );
      final adapter = await _pump(tester, screen, _day());
      await tester.tap(find.byTooltip(_l10n.journalMoreActions));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.journalLessonHistory));
      await tester.pumpAndSettle();
      expect(adapter.requests.single.path, '/Audit/Lesson/10');

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, screen, _day(), role: Role.admin);
      await tester.tap(find.byTooltip(_l10n.journalMoreActions));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.journalPickLesson), findsOneWidget);
      expect(find.text(_l10n.journalLessonHistory), findsNothing);
    });
  });
}
