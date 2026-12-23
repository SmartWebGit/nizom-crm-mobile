import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_view_switch.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

/// The lesson the day view opens on in these tests (the only one of the fake month).
const _lesson = (groupId: 1, lessonId: 10);

/// The switch with the providers the screen keeps alive, so an unsaved draft survives a tap.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  FakeJournalRepository? repo,
}) async {
  final container = ProviderContainer(
    overrides: [
      journalRepositoryProvider.overrideWithValue(
        repo ?? FakeJournalRepository(lessons: [sampleLesson()]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container
    ..listen(journalNavProvider(1), (_, _) {})
    ..listen(journalActiveLessonProvider(1), (_, _) {})
    ..listen(journalDraftProvider(_lesson), (_, _) {});

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(AppSpacing.screenH),
            child: JournalViewSwitch(groupId: 1),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

JournalView _view(ProviderContainer container) =>
    container.read(journalNavProvider(1)).view;

void main() {
  testWidgets('opens on the day and switches to the month', (tester) async {
    final container = await _pump(tester);
    expect(_view(container), JournalView.day);

    await tester.tap(find.text(_l10n.journalViewMonth));
    await tester.pumpAndSettle();

    expect(_view(container), JournalView.month);
    expect(find.text(_l10n.journalDiscardTitle), findsNothing);
  });

  testWidgets(
    'keeps the lesson that was picked when going to the month and back',
    (tester) async {
      final container = await _pump(tester);
      container.read(journalNavProvider(1).notifier).selectLesson(10);

      await tester.tap(find.text(_l10n.journalViewMonth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.journalViewDay));
      await tester.pumpAndSettle();

      expect(_view(container), JournalView.day);
      expect(container.read(journalNavProvider(1)).lessonId, 10);
    },
  );

  testWidgets(
    'asks before leaving a day with unsaved changes; "Cancel" stays',
    (tester) async {
      final container = await _pump(tester);
      container
          .read(journalDraftProvider(_lesson).notifier)
          .setTopic('Новая тема');

      await tester.tap(find.text(_l10n.journalViewMonth));
      await tester.pumpAndSettle();

      expect(find.text(_l10n.journalDiscardTitle), findsOneWidget);

      await tester.tap(find.text(_l10n.cancel));
      await tester.pumpAndSettle();

      expect(_view(container), JournalView.day);
      expect(container.read(journalDraftProvider(_lesson)).isDirty, isTrue);
    },
  );

  testWidgets('leaves the day when the person agrees to lose the changes', (
    tester,
  ) async {
    final container = await _pump(tester);
    container
        .read(journalDraftProvider(_lesson).notifier)
        .setTopic('Новая тема');

    await tester.tap(find.text(_l10n.journalViewMonth));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_l10n.journalDiscardConfirm));
    await tester.pumpAndSettle();

    expect(_view(container), JournalView.month);
  });

  group('while the changes are being saved', () {
    late FakeJournalRepository repo;
    late ProviderContainer container;
    late Future<bool> saving;

    Future<void> startSaving(WidgetTester tester) async {
      repo = FakeJournalRepository(lessons: [sampleLesson()])
        ..saveGate = Completer<void>();
      container = await _pump(tester, repo: repo);
      final notifier = container.read(journalDraftProvider(_lesson).notifier)
        ..setTopic('Новая тема');
      saving = notifier.save();
    }

    Future<void> finish(WidgetTester tester) async {
      repo.saveGate!.complete();
      expect(await saving, isTrue);
      await tester.pumpAndSettle();
    }

    testWidgets('leaving asks nothing: they reach the server', (tester) async {
      await startSaving(tester);
      await tester.tap(find.text(_l10n.journalViewMonth));
      await tester.pumpAndSettle();
      expect(find.text(_l10n.journalDiscardTitle), findsNothing);
      expect(_view(container), JournalView.month);

      await finish(tester);
      expect(repo.saved.single.$2.topic, 'Новая тема');
    });

    testWidgets('it asks about what was typed since', (tester) async {
      await startSaving(tester);
      container
          .read(journalDraftProvider(_lesson).notifier)
          .setHomework('Стр. 4');
      await tester.tap(find.text(_l10n.journalViewMonth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.journalDiscardConfirm));
      await tester.pumpAndSettle();
      expect(_view(container), JournalView.month);

      await finish(tester);
      expect(repo.saved.single.$2.topic, 'Новая тема');
      expect(container.read(journalDraftProvider(_lesson)).isDirty, isFalse);
    });
  });

  testWidgets('the month keeps nothing unsaved, so going back asks nothing', (
    tester,
  ) async {
    final container = await _pump(tester);
    container
        .read(journalNavProvider(1).notifier)
        .selectView(JournalView.month);
    await tester.pumpAndSettle();

    await tester.tap(find.text(_l10n.journalViewDay));
    await tester.pumpAndSettle();

    expect(_view(container), JournalView.day);
    expect(find.text(_l10n.journalDiscardTitle), findsNothing);
  });
}
