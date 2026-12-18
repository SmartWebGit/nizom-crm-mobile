import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'
    as pagination
    show PagedListView;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'
    hide PagedListView;
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_row_presence.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_skeletonizer.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_footer.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// One list for every paginated screen: skeleton on first load, pull-to-refresh, endless scroll
/// with a spinner or retry row at the end, an empty state, and an error state with retry. While a
/// filter reloads the list, the old rows stay (dimmed) instead of flashing a spinner.
///
/// The endless scroll is `infinite_scroll_pagination` (the next page is asked when the row
/// [_prefetchRows] from the end is built); the pages themselves stay in [PagedNotifier]. With a
/// [placeholder] the first load shows the real row drawn as a skeleton (`skeletonizer`), so the
/// skeleton has the shape of the list it stands for.
///
/// With [itemKey] (what tells one row from another: its id) a row that disappears from the list
/// (deleted, moved to another tab) closes smoothly and a row that appears in the middle or at the
/// top (just created) grows in, instead of the rows under it jumping. A list that changes wholesale
/// (another filter, another search) swaps at once, as before.
class PagedListView<T> extends StatefulWidget {
  const PagedListView({
    super.key,
    required this.value,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    this.emptyMessage,
    this.separatorHeight = AppSpacing.s3,
    this.padding,
    this.framedEmpty = true,
    this.placeholder,
    this.itemKey,
  });

  final AsyncValue<PagedState<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final String? emptyMessage;
  final double separatorHeight;

  /// Around the rows; `null`: the screen padding.
  final EdgeInsets? padding;

  /// Off when the list already lies on a white panel.
  final bool framedEmpty;

  /// A made-up item: on the first load [itemBuilder] draws it [_skeletonRows] times as a skeleton.
  /// `null`: the generic skeleton rows.
  final T? placeholder;

  /// What tells one row from another (an id): turns on the smooth leaving and appearing of rows.
  /// `null`: rows swap at once.
  final Object Function(T item)? itemKey;

  static const _skeletonRows = 6;

  /// How many rows before the end the next page is asked for (about a screen of cards).
  static const _prefetchRows = 4;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  /// A change this small is one person's action (a delete, a new row); a bigger one is the list
  /// being replaced and swaps at once.
  static const _maxAnimatedChanges = 3;

  /// Rows that left the list and are closing, in the order they had: the row and the key of the
  /// row that stood above it (`null`: it was the first).
  final Map<Object, ({T item, Object? above})> _leaving = {};

  /// Keys of the rows that were put in and are growing in.
  final Set<Object> _arriving = {};

  Object Function(T item)? get _key => widget.itemKey;

  @override
  void didUpdateWidget(PagedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final data = widget.value.value;
    final before = oldWidget.value.value?.items;
    final key = _key;
    if (data == null || key == null || before == null || before.isEmpty) {
      _leaving.clear();
      _arriving.clear();
      return;
    }
    if (!identical(data.items, before)) _track(key, before, data.items);
  }

  /// Compares the rows before and after and decides which ones close and which ones grow.
  void _track(Object Function(T) key, List<T> before, List<T> after) {
    final beforeKeys = [for (final item in before) key(item)];
    final afterKeys = [for (final item in after) key(item)];
    final kept = afterKeys.toSet().intersection(beforeKeys.toSet());
    final gone = [
      for (var i = 0; i < before.length; i++)
        if (!afterKeys.contains(beforeKeys[i])) i,
    ];
    // The rows after the last old one are the next page, not new rows.
    final lastKept = afterKeys.lastIndexWhere(kept.contains);
    final fresh = [
      for (var i = 0; i < lastKept; i++)
        if (!beforeKeys.contains(afterKeys[i])) afterKeys[i],
    ];
    if (gone.isEmpty && fresh.isEmpty) return;
    if (kept.isEmpty ||
        gone.length > _maxAnimatedChanges ||
        fresh.length > _maxAnimatedChanges) {
      _leaving.clear();
      _arriving.clear();
      return;
    }
    for (final i in gone) {
      _leaving[beforeKeys[i]] = (
        item: before[i],
        above: i == 0 ? null : beforeKeys[i - 1],
      );
    }
    _arriving.addAll(fresh);
  }

  /// The rows to draw: the real ones, with the closing ones back where they were.
  List<T> _rows(List<T> items) {
    final key = _key;
    if (key == null || _leaving.isEmpty) return items;
    final rows = [...items];
    final keys = [for (final item in items) key(item)];
    _leaving.removeWhere((id, _) => keys.contains(id));
    for (final entry in _leaving.entries) {
      final above = entry.value.above;
      final at = above == null ? 0 : keys.indexOf(above) + 1;
      rows.insert(at, entry.value.item);
      keys.insert(at, entry.key);
    }
    return rows;
  }

  void _gone(Object id) {
    if (!mounted || _leaving.remove(id) == null) return;
    setState(() {});
  }

  Widget _loading(BuildContext context) {
    final item = widget.placeholder;
    if (item == null) return const SkeletonList();
    return AppSkeletonizer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: widget.padding ?? context.screenPadding,
        itemCount: PagedListView._skeletonRows,
        separatorBuilder: (_, _) => SizedBox(height: widget.separatorHeight),
        itemBuilder: (context, _) => widget.itemBuilder(context, item),
      ),
    );
  }

  /// [rows] as the package's state: one page holding every row loaded so far.
  PagingState<int, T> _pagingState(PagedState<T> data, List<T> rows) =>
      PagingState(
        pages: [rows],
        keys: [data.pageNumber],
        hasNextPage: data.hasNextPage,
        isLoading: data.isLoadingMore,
        error: data.loadMoreError,
      );

  /// A row of the list: through [AppRowPresence] when rows can come and go.
  Widget _row(BuildContext context, T item, int index) {
    final key = _key;
    final row = FadeSlideIn(
      index: index,
      child: widget.itemBuilder(context, item),
    );
    if (key == null) return row;
    final id = key(item);
    return AppRowPresence(
      key: ValueKey(id),
      appearing: _arriving.contains(id),
      leaving: _leaving.containsKey(id),
      onAppeared: () => _arriving.remove(id),
      onGone: () => _gone(id),
      child: row,
    );
  }

  Widget _separator(BuildContext context, List<T> rows, int index) {
    final gap = SizedBox(height: widget.separatorHeight);
    final key = _key;
    if (key == null || index >= rows.length) return gap;
    // The gap under a closing or growing row moves with it.
    final id = key(rows[index]);
    return AppRowPresence(
      key: ValueKey(('gap', id)),
      appearing: _arriving.contains(id),
      leaving: _leaving.containsKey(id),
      child: gap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final data = value.value;
    final rows = data == null ? <T>[] : _rows(data.items);

    if (data == null) {
      final (state, child) = value.when(
        loading: () => ('loading', _loading(context)),
        error: (error, _) => (
          'error',
          ErrorState(
            message: errorMessage(context.l10n, error),
            onRetry: widget.onRefresh,
          ),
        ),
        data: (_) => ('loading', const SizedBox.shrink()),
      );
      return AppStateFade(state: state, child: child);
    }

    return AppStateFade(
      state: data.items.isEmpty ? 'empty' : 'list',
      child: AppRefresh(
        onRefresh: widget.onRefresh,
        child: data.items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenH,
                    ),
                    child: EmptyState(
                      message: widget.emptyMessage,
                      framed: widget.framedEmpty,
                    ),
                  ),
                ],
              )
            : AnimatedOpacity(
                opacity: value.isLoading ? 0.5 : 1,
                duration: AppMotion.resolve(context, AppMotion.base),
                curve: AppMotion.curve,
                child: ListEntrance(
                  child: pagination.PagedListView<int, T>.separated(
                    state: _pagingState(data, rows),
                    fetchNextPage: widget.onLoadMore,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: widget.padding ?? context.screenPadding,
                    separatorBuilder: (context, index) =>
                        _separator(context, rows, index),
                    builderDelegate: PagedChildBuilderDelegate<T>(
                      invisibleItemsThreshold: PagedListView._prefetchRows,
                      itemBuilder: _row,
                      newPageProgressIndicatorBuilder: (_) => PagedListFooter(
                        data: data,
                        onRetry: widget.onLoadMore,
                      ),
                      newPageErrorIndicatorBuilder: (_, _) => PagedListFooter(
                        data: data,
                        onRetry: widget.onLoadMore,
                      ),
                      noMoreItemsIndicatorBuilder: (_) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
