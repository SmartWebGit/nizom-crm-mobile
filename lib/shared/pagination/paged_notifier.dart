import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/platform/app_returns_provider.dart';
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
///
/// The list stays fresh where it stands: when it is read again with the same filters (something was
/// saved and it was invalidated, a pull, the app is back after a while), every page on screen comes
/// back at once, so the person does not lose their place.
abstract class PagedNotifier<T> extends AsyncNotifier<PagedState<T>> {
  static const int defaultPageSize = 12;

  /// The most pages one request brings back: some lists of the server give 100 rows at most.
  static const int _pagesPerRequest = 8;

  /// The most pages that come back at once, in several requests.
  static const int _maxPages = _pagesPerRequest * 5;

  /// Bumped on every reload, so a slow "load more" for old filters is dropped instead of being
  /// appended to the new list.
  int _generation = 0;

  Future<PaginatedResponse<T>> fetchPage(int pageNumber, int pageSize);

  /// What tells one row from another (an id). With it a row that is in the list already is not added
  /// a second time when rows that came to the top have pushed it to the next page. `null`: pages are
  /// added as they come.
  Object? idOf(T item) => null;

  /// Off for a list that is always run anew from its first page (a report).
  bool get keepsPages => true;

  /// What `build` returns: the first page, or every page on screen when the same list is read again.
  Future<PagedState<T>> loadFirstPage() async {
    final generation = ++_generation;
    final isAnotherFilter = state.isReloading;
    final pages = _pagesOnScreen;
    if (keepsPages) {
      ref.listen(appReturnsProvider, (_, _) => _refreshOnReturn());
    }
    try {
      return pages == 1
          ? _toState(await fetchPage(1, defaultPageSize))
          : _splitState(await _fetchPages(pages));
    } on Object {
      if (ref.mounted && generation == _generation) {
        _onFailed(isAnotherFilter: isAnotherFilter);
      }
      rethrow;
    }
  }

  int get _pagesOnScreen {
    final shown = state;
    // Another filter: the rows on screen are not this list's.
    if (!keepsPages || !shown.isRefreshing) return 1;
    final rows = shown.value?.items.length ?? 0;
    return (rows / defaultPageSize).ceil().clamp(1, _maxPages);
  }

  /// The first [pages] pages as one.
  Future<PaginatedResponse<T>> _fetchPages(int pages) async {
    if (pages <= _pagesPerRequest) return fetchPage(1, defaultPageSize * pages);
    final parts = await Future.wait([
      for (var i = 0; i * _pagesPerRequest < pages; i++)
        fetchPage(i + 1, defaultPageSize * _pagesPerRequest),
    ]);
    return PaginatedResponse(
      pageNumber: 1,
      pageSize: parts.first.pageSize,
      totalPages: parts.first.totalPages,
      totalRecords: parts.first.totalRecords,
      data: [
        for (final (i, part) in parts.indexed)
          if (i == 0)
            ...part.data
          else
            ..._newOnly(parts[i - 1].data, part.data),
      ],
    );
  }

  /// The list could not be read, and Riverpod keeps the rows on screen beside the error. They stay
  /// when they are this list's own, without the spinner of a page that is dropped now; the rows of
  /// the filter before must not pass for this one's.
  void _onFailed({required bool isAnotherFilter}) {
    final shown = state.value;
    if (shown == null) return;
    if (isAnotherFilter) {
      state = AsyncData(PagedState<T>.unknown());
    } else if (shown.isLoadingMore) {
      state = AsyncData(shown.copyWith(isLoadingMore: false));
    }
  }

  void _refreshOnReturn() {
    final rows = state.value?.items.length ?? 0;
    // Rows past the limit would not come back, and the person's place with them: a pull is theirs.
    if (rows > defaultPageSize * _maxPages) return;
    ref.invalidateSelf();
  }

  /// Appends the next page. Safe to call on every scroll event: does nothing while a page is
  /// loading or when there is no next page.
  Future<void> loadMore() async {
    // Another filter loads: the rows on screen are not the ones to go on from.
    if (state.value == null || state.isReloading) return;
    // The same list is being read again: the next page is counted from the rows that come back.
    while (ref.mounted && state.isRefreshing) {
      await _settled();
    }
    if (!ref.mounted) return;
    final current = state.value;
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
      // The rows may have changed while the page was loading (one was read): add to what is there now.
      final now = state.value ?? current;
      state = AsyncData(
        now.copyWith(
          items: [...now.items, ..._newOnly(now.items, page.data)],
          pageNumber: page.pageNumber,
          totalPages: page.totalPages,
          totalRecords: page.totalRecords,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } on Object catch (error) {
      if (generation != _generation) return;
      final now = state.value ?? current;
      state = AsyncData(
        now.copyWith(isLoadingMore: false, loadMoreError: error),
      );
    }
  }

  /// Waits for the list that is being read again: with new rows, or with the old ones if it fails.
  Future<void> _settled() async {
    try {
      await future;
    } on Object {
      // Whoever asked to read it again tells about it.
    }
  }

  /// Puts on top what has appeared since the list was read; the loaded pages and the person's place
  /// in them stay. For a list with the newest first, needs [idOf]. A failure changes nothing: the
  /// list on screen is still right.
  Future<void> addNewest() async {
    if (state.value == null) return ref.invalidateSelf();
    final generation = _generation;
    final PaginatedResponse<T> page;
    try {
      page = await fetchPage(1, defaultPageSize);
    } on Object {
      return;
    }
    if (!ref.mounted || generation != _generation) return;
    final now = state.requireValue;
    // Only what stands above the first known row is new. An unknown row below it is an old one from
    // the next page, moved up into the place of a row that is gone.
    final known = {for (final item in now.items) idOf(item)};
    final fresh = page.data
        .takeWhile((item) => !known.contains(idOf(item)))
        .toList();
    if (fresh.isEmpty) return;
    if (fresh.length == page.data.length) {
      // Nothing in common with the rows on screen: there may be a gap, so the list starts anew.
      _generation++;
      state = AsyncData(_toState(page));
      return;
    }
    state = AsyncData(
      now.copyWith(
        items: [...fresh, ...now.items],
        totalPages: page.totalPages,
        totalRecords: page.totalRecords,
      ),
    );
  }

  Iterable<T> _newOnly(List<T> items, List<T> page) {
    final known = {for (final item in items) idOf(item)};
    return page.where((item) {
      final id = idOf(item);
      return id == null || !known.contains(id);
    });
  }

  /// Changes rows in place (one was marked as read), without a request.
  void updateItems(T Function(T item) change) {
    final current = state.shown;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(items: [for (final item in current.items) change(item)]),
    );
  }

  /// Takes out the rows that are gone on the server too. The rows after them have moved up there, so
  /// the next page is counted from the rows left ([idOf] drops those that come twice). Nothing left on
  /// screen while the server has more: the list loads again.
  void removeItems(bool Function(T item) isGone) {
    final current = state.value;
    if (current == null) return;
    final rest = [
      for (final item in current.items)
        if (!isGone(item)) item,
    ];
    final gone = current.items.length - rest.length;
    if (gone == 0) return;
    if (rest.isEmpty && current.hasNextPage) {
      ref.invalidateSelf();
      return;
    }
    // A page that is loading now was asked for the old places.
    _generation++;
    state = AsyncData(
      current.copyWith(
        items: rest,
        pageNumber: current.hasNextPage
            ? rest.length ~/ defaultPageSize
            : current.pageNumber,
        totalRecords: current.totalRecords - gone,
        isLoadingMore: false,
        clearLoadMoreError: true,
      ),
    );
  }

  /// The state of several pages that came as one: their number is counted back.
  PagedState<T> _splitState(PaginatedResponse<T> page) {
    final rows = page.data;
    if (rows.length < defaultPageSize) return _toState(page);
    final totalPages = (page.totalRecords / defaultPageSize).ceil();
    final isAll = rows.length >= page.totalRecords;
    // Only whole pages, or the next one would repeat or skip rows.
    final pages = isAll ? totalPages : rows.length ~/ defaultPageSize;
    return PagedState(
      items: isAll ? rows : rows.sublist(0, pages * defaultPageSize),
      pageNumber: pages,
      totalPages: totalPages,
      totalRecords: page.totalRecords,
    );
  }

  PagedState<T> _toState(PaginatedResponse<T> page) => PagedState(
    items: page.data,
    pageNumber: page.pageNumber,
    totalPages: page.totalPages,
    totalRecords: page.totalRecords,
  );
}
