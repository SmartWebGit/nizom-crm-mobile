import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/enums/comment_category.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_entry_change.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_read_sheet.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_stepper.dart';

import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// What the sheet gave back to whoever opened it.
class _Outcome {
  bool closed = false;
  JournalEntryResult? result;
}

/// Opens the sheet from a button, the way the screens do, and waits for it to be on screen.
Future<_Outcome> _open(
  WidgetTester tester,
  Future<JournalEntryResult?> Function(BuildContext context) show,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 1000);
  addTearDown(tester.view.reset);

  final outcome = _Outcome();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: AppLocales.ru,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: AppLocales.delegates,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              outcome.result = await show(context);
              outcome.closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return outcome;
}

/// The day list's way: no `onSave`, the attendance stays on the chip of the row.
Future<_Outcome> _openForDay(
  WidgetTester tester, {
  AttendanceStatus? attendance = AttendanceStatus.present,
  double? grade,
  double? bonus,
  String? comment,
  CommentCategory? category,
  AuditStamp? audit,
}) => _open(
  tester,
  (context) => JournalEntrySheet.show(
    context,
    studentName: 'Шарипов Рустам',
    maxGrade: 10,
    attendance: attendance,
    grade: grade,
    bonusPoints: bonus,
    comment: comment,
    category: category,
    audit: audit,
  ),
);

/// The comment is the only text field of a regular lesson's cell.
Finder _comment() => find.byType(TextFormField);

Finder _done() => find.widgetWithText(AppButton, _l10n.journalEntryDone);

Finder _save() => find.widgetWithText(AppButton, _l10n.journalEntrySave);

/// The key of a grade 0..10.
Finder _gradeKey(int grade) => find.widgetWithText(AppButton, '$grade');

bool _keyEnabled(WidgetTester tester, int grade) =>
    tester.widget<AppButton>(_gradeKey(grade)).onPressed != null;

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the student, the lesson and who changed the cell last', (
    tester,
  ) async {
    await _openForDay(tester, audit: AuditStamp.tryParse(sampleAuditJson()));

    expect(find.text('Шарипов Рустам'), findsOneWidget);
    expect(
      find.text('Изменено: Али Каримов, 27.10.2026 15:25'),
      findsOneWidget,
    );
  });

  testWidgets('has no "changed" line when the API sent no stamp', (
    tester,
  ) async {
    await _openForDay(tester);

    expect(find.textContaining('Изменено'), findsNothing);
  });

  testWidgets('pressing "Done" without a change returns nothing to save', (
    tester,
  ) async {
    final outcome = await _openForDay(
      tester,
      grade: 8,
      bonus: 2,
      comment: 'Молодец',
      category: CommentCategory.values.first,
    );

    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(outcome.closed, isTrue);
    expect(outcome.result?.isEmpty, isTrue);
  });

  testWidgets('returns only the fields that were changed', (tester) async {
    final outcome = await _openForDay(tester, grade: 8, bonus: 2);

    await _press(tester, _gradeKey(9));
    await _press(tester, _done());

    final result = outcome.result!;
    expect(result.grade, 9);
    expect(result.bonusPoints, isNull);
    expect(result.comment, isNull);
    expect(result.attendance, isNull);
  });

  testWidgets('the bonus goes up and down by one', (tester) async {
    final outcome = await _openForDay(tester, bonus: 2);

    await _press(tester, find.bySemanticsLabel(_l10n.stepperIncrease));
    await _press(tester, _done());

    expect(outcome.result?.bonusPoints, 3);
  });

  testWidgets('an exam takes a typed score, a comma as the separator', (
    tester,
  ) async {
    final outcome = await _open(
      tester,
      (context) => JournalEntrySheet.show(
        context,
        studentName: 'Шарипов Рустам',
        maxGrade: 100,
        attendance: AttendanceStatus.present,
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, '75,5');
    await _press(tester, _done());

    expect(outcome.result?.grade, 75.5);
  });

  testWidgets('an exam score above 100 keeps the sheet open', (tester) async {
    final outcome = await _open(
      tester,
      (context) => JournalEntrySheet.show(
        context,
        studentName: 'Шарипов Рустам',
        maxGrade: 100,
        attendance: AttendanceStatus.present,
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, '101');
    await _press(tester, _done());

    expect(find.text(_l10n.journalNumberRange(0, 100)), findsOneWidget);
    expect(outcome.closed, isFalse);
  });

  testWidgets('a comment is trimmed, an empty one is not sent', (tester) async {
    final outcome = await _openForDay(tester);

    await tester.enterText(_comment(), '   ');
    await _press(tester, _done());
    expect(outcome.result?.comment, isNull);

    await _press(tester, find.text('open'));
    await tester.enterText(_comment(), '  Хорошо  ');
    await _press(tester, _done());
    expect(outcome.result?.comment, 'Хорошо');
  });

  testWidgets('the category is asked only once there is a comment', (
    tester,
  ) async {
    await _openForDay(tester);

    expect(find.text(_l10n.journalEntryCategory), findsNothing);
    await tester.enterText(_comment(), 'Опоздал');
    await tester.pumpAndSettle();
    expect(find.text(_l10n.journalEntryCategory), findsOneWidget);
  });

  testWidgets('an old grade above the scale is left alone, not refused', (
    tester,
  ) async {
    // The lesson was an exam once (up to 100), now it is a regular one (up to 10).
    final outcome = await _openForDay(tester, grade: 85);

    await _press(tester, _done());

    expect(outcome.closed, isTrue);
    expect(outcome.result?.grade, isNull);
  });

  testWidgets('no grade and no bonus for an absent student, only a comment', (
    tester,
  ) async {
    await _openForDay(tester, attendance: AttendanceStatus.absent);

    expect(_keyEnabled(tester, 5), isFalse);
    expect(
      tester.widget<AppStepper>(find.byType(AppStepper)).onChanged,
      isNull,
    );
    expect(tester.widget<TextFormField>(_comment()).enabled, isTrue);
    expect(find.text(_l10n.journalGradeAbsentNote), findsOneWidget);
  });

  testWidgets('no grade for a student who is not marked yet', (tester) async {
    await _openForDay(tester, attendance: null);

    expect(_keyEnabled(tester, 5), isFalse);
    expect(
      find.textContaining(_l10n.journalGradeNeedsAttendance.substring(1)),
      findsOneWidget,
    );
  });

  testWidgets('a grade taken away is not sent from the day list', (
    tester,
  ) async {
    // A draft value cannot be unset, so "empty" means "unchanged".
    final outcome = await _openForDay(tester, grade: 8);

    await _press(tester, _gradeKey(8));
    await _press(tester, _done());

    expect(outcome.result?.grade, isNull);
  });

  testWidgets('a sheet that saves itself sends a grade taken away as 0', (
    tester,
  ) async {
    JournalEntryResult? sent;
    await _open(
      tester,
      (context) => JournalEntrySheet.show(
        context,
        studentName: 'Шарипов Рустам',
        maxGrade: 10,
        attendance: AttendanceStatus.present,
        editAttendance: true,
        grade: 8,
        onSave: (result) async => sent = result,
      ),
    );

    // Nothing changed: the button says so and is off.
    expect(find.text(_l10n.journalNoChanges), findsOneWidget);
    await _press(tester, _gradeKey(8));
    await _press(tester, _save());

    expect(sent?.grade, 0);
  });

  testWidgets('a sheet that saves itself shows the failure and stays open', (
    tester,
  ) async {
    const error = ApiException(kind: ApiErrorKind.noConnection);
    final outcome = await _open(
      tester,
      (context) => JournalEntrySheet.show(
        context,
        studentName: 'Шарипов Рустам',
        maxGrade: 10,
        attendance: AttendanceStatus.present,
        editAttendance: true,
        onSave: (_) async => throw error,
      ),
    );

    await tester.enterText(_comment(), 'Опоздал на 5 минут');
    await tester.pumpAndSettle();
    await _press(tester, _save());

    expect(outcome.closed, isFalse);
    expect(find.text(errorMessage(_l10n, error)), findsOneWidget);
  });

  testWidgets('a changed cell is asked about before it closes, an untouched '
      'one closes at once', (tester) async {
    final untouched = await _openForDay(tester, comment: 'Молодец');
    await tester.tap(find.byTooltip(_l10n.actionClose));
    await tester.pumpAndSettle();
    expect(untouched.closed, isTrue);

    final outcome = await _openForDay(tester, comment: 'Молодец');
    await tester.enterText(_comment(), 'Опоздал на 5 минут');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_l10n.actionClose));
    await tester.pumpAndSettle();
    expect(outcome.closed, isFalse);

    await tester.tap(find.text(_l10n.formLeaveConfirm));
    await tester.pumpAndSettle();
    expect(outcome.closed, isTrue);
    expect(outcome.result, isNull);
  });

  testWidgets('read-only: the cell as text, nothing to type, "Close"', (
    tester,
  ) async {
    final outcome = await _open(tester, (context) async {
      await const JournalEntryReadSheet(
        studentName: 'Шарипов Рустам',
        type: LessonType.regular,
        attendance: AttendanceStatus.present,
        grade: 8,
        comment: 'Молодец',
      ).open(context);
      return null;
    });

    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Молодец'), findsOneWidget);

    await tester.tap(find.text(_l10n.journalEntryClose));
    await tester.pumpAndSettle();

    expect(outcome.closed, isTrue);
    expect(outcome.result, isNull);
  });
}
