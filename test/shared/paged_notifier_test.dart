import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_notifier.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

typedef _Fetch = Future<PaginatedResponse<int>> Function(int page);

final _fetchProvider = Provider<_Fetch>((ref) => throw UnimplementedError());

class _Numbers extends PagedNotifier<int> {
  @override
  Future<PagedState<int>> build() => loadFirstPage();

  @override
  Future<PaginatedResponse<int>> fetchPage(int pageNumber, int pageSize) =>
      ref.read(_fetchProvider)(pageNumber);

  @override
  Object? idOf(int item) => item;
}

final _numbersProvider =
    AsyncNotifierProvider.autoDispose<_Numbers, PagedState<int>>(_Numbers.new);

PaginatedResponse<int> _page(int number, List<int> items) => PaginatedResponse(
  pageNumber: number,
  pageSize: 2,
  totalPages: 2,
  totalRecords: 4,
  data: items,
);

ProviderContainer _container(_Fetch fetch) {
  final container = ProviderContainer(
    overrides: [_fetchProvider.overrideWithValue(fetch)],
  );
  addTearDown(container.dispose);
  container.listen(
    _numbersProvider,
    (_, _) {},
  ); // keeps the autoDispose provider alive
  return container;
}

void main() {
  test('loads the first page, then appends the second', () async {
    final container = _container(
      (page) async => page == 1 ? _page(1, [1, 2]) : _page(2, [3, 4]),
    );

    final first = await container.read(_numbersProvider.future);
    expect(first.items, [1, 2]);
    expect(first.hasNextPage, isTrue);

    await container.read(_numbersProvider.notifier).loadMore();
    final all = container.read(_numbersProvider).requireValue;
    expect(all.items, [1, 2, 3, 4]);
    expect(all.hasNextPage, isFalse);
  });

  test('a failed next page keeps the rows and can be retried', () async {
    var failNext = true;
    final container = _container((page) async {
      if (page == 1) return _page(1, [1, 2]);
      if (failNext) throw Exception('network');
      return _page(2, [3, 4]);
    });
    await container.read(_numbersProvider.future);
    final notifier = container.read(_numbersProvider.notifier);

    await notifier.loadMore();
    var state = container.read(_numbersProvider).requireValue;
    expect(state.items, [1, 2]);
    expect(state.loadMoreError, isNotNull);

    failNext = false;
    await notifier.loadMore();
    state = container.read(_numbersProvider).requireValue;
    expect(state.items, [1, 2, 3, 4]);
    expect(state.loadMoreError, isNull);
  });

  test('loadMore does nothing on the last page', () async {
    var calls = 0;
    final container = _container((page) async {
      calls++;
      return const PaginatedResponse(
        pageNumber: 1,
        pageSize: 2,
        totalPages: 1,
        totalRecords: 1,
        data: [1],
      );
    });
    await container.read(_numbersProvider.future);
    await container.read(_numbersProvider.notifier).loadMore();
    expect(calls, 1);
  });

  test('a row pushed to the next page by a new one is not doubled', () async {
    final container = _container(
      // 0 has come to the top meanwhile: 2 is on page 2 now.
      (page) async => page == 1 ? _page(1, [1, 2]) : _page(2, [2, 3]),
    );
    await container.read(_numbersProvider.future);
    await container.read(_numbersProvider.notifier).loadMore();
    expect(container.read(_numbersProvider).requireValue.items, [1, 2, 3]);
  });

  test('a row changed while the next page loads stays changed', () async {
    final gate = Completer<void>();
    final container = _container((page) async {
      if (page == 1) return _page(1, [1, 2]);
      await gate.future;
      return _page(2, [3, 4]);
    });
    await container.read(_numbersProvider.future);
    final notifier = container.read(_numbersProvider.notifier);
    final loading = notifier.loadMore();
    notifier.updateItems((item) => item == 1 ? 10 : item);
    gate.complete();
    await loading;
    expect(container.read(_numbersProvider).requireValue.items, [10, 2, 3, 4]);
  });

  group('addNewest', () {
    /// A list with both pages loaded; then the server's first page becomes [top].
    Future<(ProviderContainer, List<int> Function())> loaded(
      List<int> Function() top,
    ) async {
      final container = _container(
        (page) async => page == 1 ? _page(1, top()) : _page(2, [3, 4]),
      );
      await container.read(_numbersProvider.future);
      await container.read(_numbersProvider.notifier).loadMore();
      return (
        container,
        () => container.read(_numbersProvider).requireValue.items,
      );
    }

    test('a new row comes on top, the loaded pages stay', () async {
      var top = [1, 2];
      final (container, items) = await loaded(() => top);
      top = [9, 1];
      await container.read(_numbersProvider.notifier).addNewest();
      expect(items(), [9, 1, 2, 3, 4]);
    });

    test('nothing new: the state is not touched', () async {
      final (container, _) = await loaded(() => [1, 2]);
      final before = container.read(_numbersProvider);
      await container.read(_numbersProvider.notifier).addNewest();
      expect(container.read(_numbersProvider), same(before));
    });

    test('a whole page of new rows: the list starts anew, no gap', () async {
      var top = [1, 2];
      final (container, items) = await loaded(() => top);
      top = [9, 8];
      await container.read(_numbersProvider.notifier).addNewest();
      expect(items(), [9, 8]);
    });

    test('an old row in the place of a gone one is not new', () async {
      var top = [1, 2];
      final container = _container((page) async => _page(page, top));
      await container.read(_numbersProvider.future);
      final notifier = container.read(_numbersProvider.notifier)
        ..removeItems((item) => item == 1);
      // 9 has just come, 3 has moved up from the next page.
      top = [9, 2, 3];
      await notifier.addNewest();
      expect(container.read(_numbersProvider).requireValue.items, [9, 2]);
    });

    test('a failure keeps the list', () async {
      var fail = false;
      final (container, items) = await loaded(
        () => fail ? throw Exception('network') : [1, 2],
      );
      fail = true;
      await container.read(_numbersProvider.notifier).addNewest();
      expect(items(), [1, 2, 3, 4]);
    });
  });

  test('the last row on screen gone: the rest is loaded again', () async {
    var firstPage = [1];
    final container = _container((page) async => _page(page, firstPage));
    await container.read(_numbersProvider.future);
    firstPage = [2, 3];
    container.read(_numbersProvider.notifier).removeItems((item) => item == 1);
    expect((await container.read(_numbersProvider.future)).items, [2, 3]);
  });
}
