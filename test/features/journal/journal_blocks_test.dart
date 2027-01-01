import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_theme.dart';
import 'package:nizom_crm_mobile/features/journal/data/journal_repository.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_block.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_lesson.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_month_grid.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_navigation.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_period.dart';
import 'package:nizom_crm_mobile/features/journal/domain/journal_view.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_draft_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_lessons_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_navigation_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/providers/journal_periods_provider.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_day_nav.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_month_bar.dart';
import 'package:nizom_crm_mobile/features/journal/presentation/widgets/journal_title.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations_ru.dart';

import '../../support/fake_http_adapter.dart';
import 'support/fake_journal_repository.dart';

final _l10n = AppLocalizationsRu();

JournalBlock _block(
  int id,
  String name,
  DateTime from,
  DateTime to, {
  bool isCurrent = false,
}) =>
    JournalBlock(id: id, name: name, from: from, to: to, isCurrent: isCurrent);

final _first = _block(
  1,
  'Блок 1: 1–5 декабря',
  DateTime(2026, 12),
  DateTime(2026, 12, 5),
);
final _second = _block(
  2,
  'Блок 2: 15–20 декабря',
  DateTime(2026, 12, 15),
  DateTime(2026, 12, 20),
  isCurrent: true,
);
final _third = _block(
  3,
  'Блок 3: 28 декабря — 3 января',
  DateTime(2026, 12, 28),
  DateTime(2027, 1, 3),
);

ProviderContainer _container(FakeJournalRepository repo) {
  final container = ProviderContainer(
    overrides: [
      journalRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWithValue(Role.mentor),
      isReadOnlyProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  container.listen(journalNavProvider(1), (_, _) {});
  return container;
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  FakeJournalRepository repo,
  Widget child,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(360, 800);
  addTearDown(tester.view.reset);
  final container = _container(repo);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: AppLocales.ru,
        supportedLocales: AppLocales.supported,
        localizationsDelegates: AppLocales.delegates,
        home: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('JournalBlock.tryParse', () {
    test('reads the answer of /periods', () {
      final block = JournalBlock.tryParse({
        'id': 2,
        'name': 'Блок 2: 15–20 декабря',
        'from': '2026-12-15',
        'to': '2026-12-20T00:00:00Z',
        'lessonCount': 3,
        'isCurrent': true,
      })!;

      expect(block.id, 2);
      expect(block.name, 'Блок 2: 15–20 декабря');
      expect(block.from, DateTime(2026, 12, 15));
      expect(block.to, DateTime(2026, 12, 20));
      expect(block.lessonCount, 3);
      expect(block.isCurrent, isTrue);
      expect(block.query, {'periodId': 2});
    });

    test('a block without dates is left out', () {
      expect(JournalBlock.tryParse({'id': 1, 'name': 'Блок 1'}), isNull);
    });
  });

  group('the block on screen', () {
    const current = JournalMonth(2026, 12);

    test('opens on the one the server calls current, else on the last', () {
      expect(
        activePeriod([_first, _second, _third], picked: null, current: current),
        _second,
      );
      expect(
        activePeriod([_first, _third], picked: null, current: current),
        _third,
      );
    });

    test('a picked block is found again by its id when it has changed', () {
      final longer = _block(
        1,
        'Блок 1: 1–8 декабря',
        DateTime(2026, 12),
        DateTime(2026, 12, 8),
      );
      expect(
        activePeriod([longer, _second], picked: _first, current: current),
        same(longer),
      );
    });

    test(
      'what is on screen stays when another block becomes the current one',
      () {
        final blocks = [_first, _second, _third];
        expect(
          activePeriod(blocks, picked: null, shown: _first, current: current),
          _first,
        );
        expect(
          activePeriod(
            [_second],
            picked: null,
            shown: _first,
            current: current,
          ),
          _second,
        );
      },
    );

    test('months: the pick, else what is on screen, else the default one', () {
      const months = [JournalMonth(2026, 10), JournalMonth(2026, 11)];
      JournalPeriod? open({JournalMonth? picked, JournalMonth? shown}) =>
          activePeriod(months, picked: picked, shown: shown, current: current);
      expect(open(), months.last);
      expect(open(shown: months.first), months.first);
      expect(open(shown: const JournalMonth(2026, 9)), months.last);
      expect(open(picked: current, shown: months.first), current);
    });

    test('a picked block that is gone gives way to the default one', () {
      expect(
        activePeriod([_first, _second], picked: _third, current: current),
        _second,
      );
    });

    test('an extra lesson belongs to the last block begun by its date', () {
      final blocks = [_first, _second, _third];
      expect(periodOfDate(blocks, DateTime(2026, 12, 10)), _first);
      expect(periodOfDate(blocks, DateTime(2026, 12, 15)), _second);
      expect(periodOfDate(blocks, DateTime(2026, 11, 20)), _first);
      expect(
        periodOfDate(const [], DateTime(2026, 11, 20)),
        const JournalMonth(2026, 11),
      );
    });
  });

  group('requests', () {
    (JournalRepository, FakeHttpAdapter) repository(
      ResponseBody Function(RequestOptions options) answer,
    ) {
      final adapter = FakeHttpAdapter((options) async => answer(options));
      return (JournalRepository(fakeDio(adapter)), adapter);
    }

    test('a block goes as periodId, a month as year and month', () async {
      final (journal, adapter) = repository(
        (_) => jsonBody({'data': <Object>[]}),
      );
      await journal.getLessons(7, _second);
      await journal.getLessons(7, const JournalMonth(2026, 11));

      expect(adapter.requests.first.path, '/Journal/7/lessons');
      expect(adapter.requests.first.queryParameters, {'periodId': 2});
      expect(adapter.requests.last.queryParameters, {
        'year': 2026,
        'month': 11,
      });
    });

    test('blocks come sorted by date', () async {
      final (journal, adapter) = repository(
        (_) => jsonBody({
          'data': [
            {'id': 2, 'name': 'B', 'from': '2026-12-15', 'to': '2026-12-20'},
            {'id': 1, 'name': 'A', 'from': '2026-12-01', 'to': '2026-12-05'},
          ],
        }),
      );
      final blocks = await journal.getBlocks(7);
      expect(adapter.requests.single.path, '/Journal/7/periods');
      expect([for (final block in blocks) block.id], [1, 2]);
    });

    test(
      'a server without this route means no blocks, not a failure',
      () async {
        final (journal, _) = repository(
          (_) => jsonBody(<String, Object>{}, statusCode: 404),
        );
        expect(await journal.getBlocks(7), isEmpty);
      },
    );
  });

  test('an ordinary group goes by months', () async {
    final container = _container(
      FakeJournalRepository(
        months: const [JournalMonth(2000, 2), JournalMonth(2000, 1)],
      ),
    )..listen(journalActivePeriodProvider(1), (_, _) {});
    await container.pump();
    await pumpEventQueue();

    expect(container.read(journalPeriodsProvider(1)).value, const [
      JournalMonth(2000, 1),
      JournalMonth(2000, 2),
    ]);
    expect(
      container.read(journalActivePeriodProvider(1)).value,
      const JournalMonth(2000, 2),
    );
  });

  testWidgets('the bar names the block and steps to its neighbours', (
    tester,
  ) async {
    final container = await _pump(
      tester,
      FakeJournalRepository(blocks: [_first, _second, _third]),
      const JournalMonthBar(groupId: 1),
    );
    expect(find.text('Блок 2: 15–20 декабря'), findsOneWidget);

    await tester.tap(find.byTooltip(_l10n.periodForward));
    await tester.pumpAndSettle();
    expect(find.text('Блок 3: 28 декабря — 3 января'), findsOneWidget);
    expect(container.read(journalActivePeriodProvider(1)).value, _third);

    await tester.tap(find.byTooltip(_l10n.periodBack));
    await tester.pumpAndSettle();
    expect(container.read(journalActivePeriodProvider(1)).value, _second);
  });

  testWidgets('a tap on the name of the block lists them all', (tester) async {
    final container = await _pump(
      tester,
      FakeJournalRepository(blocks: [_first, _second, _third]),
      const JournalMonthBar(groupId: 1),
    );
    await tester.tap(find.text('Блок 2: 15–20 декабря'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блок 1: 1–5 декабря'));
    await tester.pumpAndSettle();

    expect(container.read(journalActivePeriodProvider(1)).value, _first);
  });

  testWidgets('the title of the table picks a block too', (tester) async {
    final repo = FakeJournalRepository(
      blocks: [_first, _second],
      monthGrid: JournalMonthGrid.fromJson(sampleMonthJson()),
    );
    final container = await _pump(tester, repo, const JournalTitle(groupId: 1));
    container
        .read(journalNavProvider(1).notifier)
        .selectView(JournalView.month);
    await tester.pumpAndSettle();
    expect(repo.gridPeriods.last, _second);

    await tester.tap(find.textContaining('Блок 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Блок 1: 1–5 декабря'));
    await tester.pumpAndSettle();

    expect(repo.gridPeriods.last, _first);
    expect(find.textContaining('Блок 1'), findsOneWidget);
  });

  testWidgets('the day steps over the edge of a block', (tester) async {
    JournalLesson lesson(int id, String date) =>
        JournalLesson.fromJson({'id': id, 'lessonDate': date, 'dayOfWeek': 2});
    final repo = _BlockLessons(
      {
        1: [lesson(11, '2026-12-01'), lesson(12, '2026-12-05')],
        2: [lesson(21, '2026-12-15'), lesson(22, '2026-12-20')],
      },
      blocks: [_first, _second],
    );
    final container = await _pump(
      tester,
      repo,
      const JournalDayNav(groupId: 1),
    );
    expect(find.text(_l10n.journalViewBlock), findsOneWidget);
    expect(find.text(_l10n.journalViewMonth), findsNothing);

    container.read(journalNavProvider(1).notifier).selectLesson(21);
    await tester.pumpAndSettle();
    await tester.tap(find.text('‹ 5\u00A0дек'));
    await tester.pumpAndSettle();

    expect(container.read(journalActivePeriodProvider(1)).value, _first);
    expect(container.read(journalActiveLessonProvider(1)).value?.id, 12);
  });

  testWidgets('a reload keeps the lesson and what is typed on it', (
    tester,
  ) async {
    JournalLesson lesson(int id, String date) =>
        JournalLesson.fromJson({'id': id, 'lessonDate': date, 'dayOfWeek': 2});
    final repo = _BlockLessons(
      {
        1: [lesson(11, '2000-01-03'), lesson(12, '2000-01-05')],
        2: [lesson(21, '2000-01-15')],
      },
      blocks: [
        _block(1, 'A', DateTime(2000), DateTime(2000, 1, 5), isCurrent: true),
        _block(2, 'B', DateTime(2000, 1, 15), DateTime(2000, 1, 20)),
      ],
    );
    final container = await _pump(
      tester,
      repo,
      const JournalMonthBar(groupId: 1),
    );
    container.listen(journalActiveLessonProvider(1), (_, _) {});
    await tester.pumpAndSettle();
    final shown = container.read(journalActiveLessonProvider(1)).value!;
    expect(shown.id, 12);
    final draft = journalDraftProvider((groupId: 1, lessonId: shown.id));
    container.listen(draft, (_, _) {});
    container.read(draft.notifier).setTopic('Списки');

    // The first block got a lesson and another name, and the second one is the current now.
    repo.blocks = [
      _block(1, 'A+', DateTime(2000), DateTime(2000, 1, 8)),
      _block(
        2,
        'B',
        DateTime(2000, 1, 15),
        DateTime(2000, 1, 20),
        isCurrent: true,
      ),
    ];
    repo.byBlock[1]!.add(lesson(13, '2000-01-08'));
    container
      ..invalidate(journalBlocksProvider(1))
      ..invalidate(journalLessonsProvider);
    await tester.pumpAndSettle();

    expect(find.text('A+'), findsOneWidget);
    expect(container.read(journalActiveLessonProvider(1)).value?.id, 12);
    expect(container.read(draft).topic, 'Списки');
  });
}

/// Lessons by the id of the block they were asked for; `blocks` may change between the calls.
class _BlockLessons extends FakeJournalRepository {
  _BlockLessons(this.byBlock, {required super.blocks});

  final Map<int, List<JournalLesson>> byBlock;

  @override
  Future<List<JournalLesson>> getLessons(
    int groupId,
    JournalPeriod period,
  ) async => byBlock[(period as JournalBlock).id]!;
}
