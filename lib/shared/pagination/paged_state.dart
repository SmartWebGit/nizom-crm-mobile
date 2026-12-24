import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a paginated list screen shows: the pages loaded so far and what is happening next.
class PagedState<T> {
  const PagedState({
    required this.items,
    required this.pageNumber,
    required this.totalPages,
    required this.totalRecords,
    this.isLoadingMore = false,
    this.loadMoreError,
  }) : isUnknown = false;

  /// Nothing is known of the list: the first page of another filter could not be read, and the rows
  /// on screen before were not its own.
  const PagedState.unknown()
    : items = const [],
      pageNumber = 0,
      totalPages = 0,
      totalRecords = 0,
      isLoadingMore = false,
      loadMoreError = null,
      isUnknown = true;

  final List<T> items;
  final int pageNumber;
  final int totalPages;
  final int totalRecords;
  final bool isLoadingMore;

  /// Set when loading the next page failed; the list shows a retry row at its end.
  final Object? loadMoreError;

  /// Not an empty list: [PagedState.unknown].
  final bool isUnknown;

  bool get hasNextPage => pageNumber < totalPages;

  PagedState<T> copyWith({
    List<T>? items,
    int? pageNumber,
    int? totalPages,
    int? totalRecords,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return PagedState(
      items: items ?? this.items,
      pageNumber: pageNumber ?? this.pageNumber,
      totalPages: totalPages ?? this.totalPages,
      totalRecords: totalRecords ?? this.totalRecords,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }
}

extension PagedValue<T> on AsyncValue<PagedState<T>> {
  /// The rows to show; `null` when there are none yet: the first load, or a filter that could not be
  /// read.
  PagedState<T>? get shown {
    final state = value;
    return state == null || state.isUnknown ? null : state;
  }

  /// How many rows there are under the filters on screen, for a title or a tab. `null` while another
  /// filter loads: the old number is not its own. The same list read again keeps its number.
  int? get shownTotal => isReloading ? null : shown?.totalRecords;
}
