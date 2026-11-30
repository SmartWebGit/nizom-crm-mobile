import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

/// Base for every paginated list (groups, students, payments...). A feature subclass only says how
/// to fetch one page and what the first page depends on:
///
/// ```dart
/// class GroupsListNotifier extends PagedNotifier<Group> {
///   @override
///   Future<PagedState<Group>> build() {
///     ref.watch(groupsFilterProvider); // a filter change reloads from page 1
///     return loadFirstPage();
///   }
///
///   @override
///   Future<PaginatedResponse<Group>> fetchPage(int pageNumber, int pageSize) => ...;
/// }
/// ```
abstract class PagedNotifier<T>
    extends AutoDisposeAsyncNotifier<PagedState<T>> {
  static const int defaultPageSize = 12;

  /// Bumped on every reload, so a slow "load more" for old filters is dropped instead of being
  /// appended to the new list.
  int _generation = 0;

  Future<PaginatedResponse<T>> fetchPage(int pageNumber, int pageSize);

  Future<PagedState<T>> loadFirstPage() async {
    _generation++;
    final page = await fetchPage(1, defaultPageSize);
    return _toState(page);
  }

  /// Appends the next page. Safe to call on every scroll event: does nothing while a page is
  /// loading or when there is no next page.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasNextPage) {
      return;
    }

    final generation = _generation;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await fetchPage(current.pageNumber + 1, defaultPageSize);
      if (generation != _generation) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.data],
          pageNumber: page.pageNumber,
          totalPages: page.totalPages,
          totalRecords: page.totalRecords,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } on Object catch (error) {
      if (generation != _generation) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreError: error),
      );
    }
  }

  PagedState<T> _toState(PaginatedResponse<T> page) => PagedState(
    items: page.data,
    pageNumber: page.pageNumber,
    totalPages: page.totalPages,
    totalRecords: page.totalRecords,
  );
}
