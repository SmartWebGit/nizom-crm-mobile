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
}
