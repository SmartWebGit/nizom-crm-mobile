import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/core/enums/attendance_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/domain/comment_category.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_entry_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/models/audit_stamp.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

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

Finder _field(int index) => find.byType(TextFormField).at(index);

Finder _done() => find.widgetWithText(AppButton, _l10n.journalEntryDone);

bool _isEnabled(WidgetTester tester, int index) => tester
    .widget<TextField>(
      find.descendant(of: _field(index), matching: find.byType(TextField)),
    )
    .enabled!;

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

    await tester.enterText(_field(0), '9');
    await tester.tap(_done());
    await tester.pumpAndSettle();

    final result = outcome.result!;
    expect(result.grade, 9);
    expect(result.bonusPoints, isNull);
    expect(result.comment, isNull);
    expect(result.attendance, isNull);
  });

  testWidgets('accepts a comma as the decimal separator', (tester) async {
    final outcome = await _openForDay(tester);

    await tester.enterText(_field(0), '7,5');
    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(outcome.result?.grade, 7.5);
  });

  testWidgets('a comment is trimmed, an empty one is not sent', (tester) async {
    final outcome = await _openForDay(tester);

    await tester.enterText(_field(2), '   ');
    await tester.tap(_done());
    await tester.pumpAndSettle();
    expect(outcome.result?.comment, isNull);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(2), '  Хорошо  ');
    await tester.tap(_done());
    await tester.pumpAndSettle();
    expect(outcome.result?.comment, 'Хорошо');
  });

  testWidgets('a grade above the scale of the lesson keeps the sheet open', (
    tester,
  ) async {
    final outcome = await _openForDay(tester);

    await tester.enterText(_field(0), '11');
    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalNumberRange(0, 10)), findsOneWidget);
    expect(outcome.closed, isFalse);
  });

  testWidgets('a bonus above 30 keeps the sheet open', (tester) async {
    final outcome = await _openForDay(tester);

    await tester.enterText(_field(1), '31');
    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(find.text(_l10n.journalNumberRange(0, 30)), findsOneWidget);
    expect(outcome.closed, isFalse);
  });

  testWidgets('an old grade above the scale is left alone, not refused', (
    tester,
  ) async {
    // The lesson was an exam once (up to 100), now it is a regular one (up to 10).
    final outcome = await _openForDay(tester, grade: 85);

    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(outcome.closed, isTrue);
    expect(outcome.result?.grade, isNull);
  });

  testWidgets('no grade and no bonus for an absent student, only a comment', (
    tester,
  ) async {
    await _openForDay(tester, attendance: AttendanceStatus.absent);

    expect(_isEnabled(tester, 0), isFalse);
    expect(_isEnabled(tester, 1), isFalse);
    expect(_isEnabled(tester, 2), isTrue);
    expect(find.text(_l10n.journalGradeAbsentNote), findsOneWidget);
  });

  testWidgets('no grade for a student who is not marked yet', (tester) async {
    await _openForDay(tester, attendance: null);

    expect(_isEnabled(tester, 0), isFalse);
    expect(find.text(_l10n.journalGradeAbsentNote), findsOneWidget);
  });

  testWidgets('a field that was emptied is not sent from the day list', (
    tester,
  ) async {
    // In the day list a draft value cannot be unset, so "empty" means "unchanged".
    final outcome = await _openForDay(tester, grade: 8);

    await tester.enterText(_field(0), '');
    await tester.tap(_done());
    await tester.pumpAndSettle();

    expect(outcome.result?.grade, isNull);
  });

  testWidgets('a sheet that saves itself sends an emptied grade as 0', (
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

    await tester.enterText(_field(0), '');
    await tester.tap(find.widgetWithText(AppButton, _l10n.journalEntrySave));
    await tester.pumpAndSettle();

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

    await tester.enterText(_field(2), 'Опоздал на 5 минут');
    await tester.tap(find.widgetWithText(AppButton, _l10n.journalEntrySave));
    await tester.pumpAndSettle();

    expect(outcome.closed, isFalse);
    expect(find.text(errorMessage(_l10n, error)), findsOneWidget);
  });

  testWidgets('read-only: the cell as text, nothing to type, "Close"', (
    tester,
  ) async {
    final outcome = await _open(
      tester,
      (context) => JournalEntrySheet.show(
        context,
        studentName: 'Шарипов Рустам',
        maxGrade: 10,
        attendance: AttendanceStatus.present,
        readOnly: true,
        grade: 8,
        comment: 'Молодец',
      ),
    );

    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Молодец'), findsOneWidget);

    await tester.tap(find.text(_l10n.journalEntryClose));
    await tester.pumpAndSettle();

    expect(outcome.closed, isTrue);
    expect(outcome.result, isNull);
  });
}
