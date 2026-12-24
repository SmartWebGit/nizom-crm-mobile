import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/platform/app_returns_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/filter_value.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_view.dart';

import '../support/test_app.dart';

/// A server with [rows], cut into pages as the real one does.
class _Server {
  _Server(int count) : rows = [for (var i = 1; i <= count; i++) i];

  List<int> rows;
  bool fails = false;

  /// The most rows one page may hold.
  int cap = 200;

  /// `(page, size)` of every request.
  final asked = <(int, int)>[];

  Future<PaginatedResponse<int>> page(int number, int size) async {
    asked.add((number, size));
    if (fails) throw Exception('network');
    final taken = math.min(size, cap);
    final from = math.min((number - 1) * taken, rows.length);
    return PaginatedResponse(
      pageNumber: number,
      pageSize: taken,
      totalPages: (rows.length / taken).ceil(),
      totalRecords: rows.length,
      data: rows.sublist(from, math.min(from + taken, rows.length)),
    );
  }
}

final _serverProvider = Provider<_Server>((ref) => throw UnimplementedError());

final _filterProvider = NotifierProvider<FilterValue<int>, int?>(
  FilterValue<int>.new,
);

class _Rows extends PagedNotifier<int> {
  @override
  Future<PagedState<int>> build() {
    ref.watch(_filterProvider);
    return loadFirstPage();
  }

  @override
  Future<PaginatedResponse<int>> fetchPage(int pageNumber, int pageSize) =>
      ref.read(_serverProvider).page(pageNumber, pageSize);
}

final _rowsProvider = AsyncNotifierProvider.autoDispose<_Rows, PagedState<int>>(
  _Rows.new,
);

class _Report extends _Rows {
  @override
  bool get keepsPages => false;
}

final _reportProvider =
    AsyncNotifierProvider.autoDispose<_Report, PagedState<int>>(_Report.new);

void main() {
  late _Server server;

  ProviderContainer container() {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [_serverProvider.overrideWithValue(server)],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// The list with [pages] pages on screen.
  Future<ProviderContainer> loaded(int pages) async {
    final scope = container()..listen(_rowsProvider, (_, _) {});
    await scope.read(_rowsProvider.future);
    for (var i = 1; i < pages; i++) {
      await scope.read(_rowsProvider.notifier).loadMore();
    }
    server.asked.clear();
    return scope;
  }

  PagedState<int> shown(ProviderContainer scope) =>
      scope.read(_rowsProvider).requireValue;

  test('the same list read again brings back every page on screen', () async {
    server = _Server(40);
    final scope = await loaded(2);
    server.rows = [0, ...server.rows.where((row) => row != 5)];

    scope.invalidate(_rowsProvider);
    // The old rows and their number stay while it loads.
    expect(scope.read(_rowsProvider).shownTotal, 40);
    await scope.read(_rowsProvider.future);
    expect(server.asked, [(1, 24)]);
    expect(shown(scope).items, server.rows.take(24));
    expect(shown(scope).pageNumber, 2);
    expect(shown(scope).totalPages, 4);

    // The next page goes on from there.
    await scope.read(_rowsProvider.notifier).loadMore();
    expect(server.asked.last, (3, 12));
    expect(shown(scope).items, server.rows.take(36));
  });

  test('another filter starts from the first page', () async {
    server = _Server(40);
    final scope = await loaded(3);
    scope.read(_filterProvider.notifier).set(1);
    expect(scope.read(_rowsProvider).shownTotal, isNull);
    await scope.read(_rowsProvider.future);
    expect(server.asked, [(1, 12)]);
    expect(shown(scope).items, hasLength(12));
  });

  test('the server gives fewer rows than asked: whole pages only', () async {
    server = _Server(40);
    final scope = await loaded(3);
    server.cap = 30;
    scope.invalidate(_rowsProvider);
    await scope.read(_rowsProvider.future);
    expect(shown(scope).items, server.rows.take(24));
    expect(shown(scope).pageNumber, 2);
    expect(shown(scope).hasNextPage, isTrue);
  });

  test('the list became shorter than what was on screen', () async {
    server = _Server(40);
    final scope = await loaded(3);
    server.rows = [1, 2, 3];
    scope.invalidate(_rowsProvider);
    await scope.read(_rowsProvider.future);
    expect(shown(scope).items, [1, 2, 3]);
    expect(shown(scope).hasNextPage, isFalse);

    server.rows = [for (var i = 1; i <= 15; i++) i];
    scope.invalidate(_rowsProvider);
    await scope.read(_rowsProvider.future);
    expect(shown(scope).items, server.rows.take(12));
    expect(shown(scope).hasNextPage, isTrue);
  });

  test('back in the app: the list reads itself again; a failure keeps the '
      'rows', () async {
    server = _Server(40);
    final scope = await loaded(2);
    server.rows = [0, ...server.rows];
    scope.read(appReturnsProvider.notifier).add();
    await scope.read(_rowsProvider.future);
    expect(server.asked, [(1, 24)]);
    expect(shown(scope).items.first, 0);

    server.fails = true;
    scope.read(appReturnsProvider.notifier).add();
    await expectLater(scope.read(_rowsProvider.future), throwsException);
    expect(scope.read(_rowsProvider).value?.items, server.rows.take(24));
  });

  test('a list deeper than one request can bring back is left alone', () async {
    server = _Server(200);
    final scope = await loaded(9);
    scope.read(appReturnsProvider.notifier).add();
    await pumpEventQueue();
    expect(server.asked, isEmpty);
    expect(shown(scope).items, hasLength(108));
  });

  test('a report is not run again by itself', () async {
    server = _Server(40);
    final scope = container()..listen(_reportProvider, (_, _) {});
    await scope.read(_reportProvider.future);
    await scope.read(_reportProvider.notifier).loadMore();
    server.asked.clear();
    scope.read(appReturnsProvider.notifier).add();
    await pumpEventQueue();
    expect(server.asked, isEmpty);

    scope.invalidate(_reportProvider);
    await scope.read(_reportProvider.future);
    expect(server.asked, [(1, 12)]);
  });

  group('on screen', () {
    final visible = ValueNotifier(true);

    Future<ProviderContainer> pump(WidgetTester tester) async {
      visible.value = true;
      server = _Server(40);
      await pumpApp(
        tester,
        ValueListenableBuilder(
          valueListenable: visible,
          builder: (context, isVisible, child) => Offstage(
            offstage: !isVisible,
            child: TickerMode(enabled: isVisible, child: child!),
          ),
          child: Consumer(
            builder: (context, ref, _) => PagedListView<int>(
              value: ref.watch(_rowsProvider),
              itemKey: (row) => row,
              itemBuilder: (_, row) =>
                  SizedBox(height: 60, child: Text('row $row')),
              onRefresh: () => ref.refresh(_rowsProvider.future),
              onLoadMore: () => ref.read(_rowsProvider.notifier).loadMore(),
            ),
          ),
        ),
        overrides: [_serverProvider.overrideWithValue(server)],
      );
      await tester.pumpAndSettle();
      return ProviderScope.containerOf(
        tester.element(find.byType(PagedListView<int>)),
      );
    }

    double offset(WidgetTester tester) => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;

    testWidgets('the place in the list stays when it is read again', (
      tester,
    ) async {
      final scope = await pump(tester);
      // Past the first page: the next one loads on the way.
      for (var i = 0; i < 3; i++) {
        await tester.drag(
          find.byType(PagedListView<int>),
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
      }
      final before = offset(tester);
      expect(before, greaterThan(12 * 60));

      final onScreen = (before / (60 + AppSpacing.s3)).floor() + 2;
      server.rows = [
        for (final row in server.rows) row == onScreen ? 1400 : row,
      ];
      scope.read(appReturnsProvider.notifier).add();
      await tester.pumpAndSettle();
      expect(offset(tester), before);
      expect(find.text('row 1400'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a covered list waits until it is shown', (tester) async {
      final scope = await pump(tester);
      server.asked.clear();
      visible.value = false;
      await tester.pumpAndSettle();
      server.rows = [0, ...server.rows];
      scope.read(appReturnsProvider.notifier).add();
      await tester.pumpAndSettle();
      expect(server.asked, isEmpty);

      visible.value = true;
      await tester.pumpAndSettle();
      expect(server.asked, hasLength(1));
      expect(find.text('row 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
