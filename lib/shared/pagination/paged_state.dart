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
  });

  final List<T> items;
  final int pageNumber;
  final int totalPages;
  final int totalRecords;
  final bool isLoadingMore;

  /// Set when loading the next page failed; the list shows a retry row at its end.
  final Object? loadMoreError;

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

extension PagedValueTotal<T> on AsyncValue<PagedState<T>> {
  /// How many rows there are under the filters on screen, for a title or a tab. `null` while another
  /// filter loads: the old number is not its own. The same list read again keeps its number.
  int? get shownTotal => isReloading ? null : value?.totalRecords;
}
