import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_status.dart';
import 'package:nizom_crm_mobile/core/enums/lesson_type.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_lesson_check.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_held_sheet.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

import '../../support/test_app.dart';
import 'support/fake_journal_repository.dart';

JournalLesson _lesson(int id) => JournalLesson(
  id: id,
  date: DateTime(2000, 1, id),
  weekday: Weekday.monday,
  type: LessonType.regular,
  status: LessonStatus.scheduled,
  canEdit: true,
  canSetHeld: true,
);

void main() {
  final l10n = AppLocalizationsRu();

  Future<FakeJournalRepository> open(WidgetTester tester) async {
    final repository = FakeJournalRepository(
      lessons: [_lesson(3), _lesson(5), _lesson(7)],
    );
    await pumpApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => JournalHeldSheet.show(
            context,
            groupId: 7,
            period: const JournalMonth(2000, 1),
          ),
          child: const Text('open'),
        ),
      ),
      overrides: [journalRepositoryProvider.overrideWithValue(repository)],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return repository;
  }

  Future<void> toggle(WidgetTester tester, int index) async {
    await tester.tap(find.byType(JournalHeldLessonCheck).at(index));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.actionClose));
    await tester.pumpAndSettle();
  }

  testWidgets('every lesson is checked; an unchecked one is not sent', (
    tester,
  ) async {
    final repository = await open(tester);
    expect(find.text(l10n.journalMarkHeldSubmit(3)), findsOneWidget);
    await toggle(tester, 1);
    await tester.tap(
      find.widgetWithText(AppButton, l10n.journalMarkHeldSubmit(2)),
    );
    await tester.pumpAndSettle();
    final (ids, held) = repository.heldBulkCalls.single;
    expect(ids, unorderedEquals([3, 7]));
    expect(held, isTrue);
    expect(find.byType(JournalHeldSheet), findsNothing);
  });

  testWidgets('an unchecked lesson is asked about before closing; the same '
      'choice as at the start is not', (tester) async {
    await open(tester);
    await toggle(tester, 1);
    await close(tester);
    expect(find.text(l10n.formLeaveTitle), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(JournalHeldSheet), findsOneWidget);

    await toggle(tester, 1);
    await close(tester);
    expect(find.text(l10n.formLeaveTitle), findsNothing);
    expect(find.byType(JournalHeldSheet), findsNothing);
  });
}
