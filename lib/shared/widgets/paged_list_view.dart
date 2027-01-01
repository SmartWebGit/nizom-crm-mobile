import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart'
    hide PagedListView;
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_row_presence.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_skeletonizer.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_list_footer.dart';
import 'package:nizom_crm_mobile/shared/widgets/paged_row_tracker.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// One list for every paginated screen: skeleton on first load, pull-to-refresh, endless scroll,
/// empty and error states.
///
/// The first non-empty load plays a lightweight GPU cascade (`FadeSlideIn`) on the first visible
/// rows while the skeleton fades out cleanly without double-fading; subsequent filter reloads keep
/// rows visible under a slim top progress indicator (no full-viewport `Opacity` layer) and swap
/// cleanly without re-cascading. With [itemKey], individual insertions/removals animate smoothly
/// with one [AppRowPresence] per row (including its bottom gap).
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
    this.header,
  }) : assert(
         header == null || placeholder != null,
         'The generic skeleton fills the screen: with a header give a placeholder',
       );

  final AsyncValue<PagedState<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final String? emptyMessage;
  final double separatorHeight;
  final EdgeInsets? padding;
  final bool framedEmpty;
  final T? placeholder;
  final Object Function(T item)? itemKey;
  final Widget? header;

  static const _skeletonRows = 6;
  static const _prefetchRows = 4;

  @override
  State<PagedListView<T>> createState() => _PagedListViewState<T>();
}

class _PagedListViewState<T> extends State<PagedListView<T>> {
  final _tracker = PagedRowTracker<T>();

  /// Cascade runs only on the first non-empty load, never on filter reloads.
  bool _initialEntranceConsumed = false;
  bool _cascadeActive = false;

  Object Function(T item)? get _key => widget.itemKey;

  @override
  void initState() {
    super.initState();
    _syncEntrance(widget.value.shown);
  }

  @override
  void didUpdateWidget(PagedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final data = widget.value.shown;
    _syncEntrance(data);
    final before = oldWidget.value.shown?.items;
    final key = _key;
    if (data == null || key == null || before == null || before.isEmpty) {
      _tracker.reset();
      return;
    }
    if (!identical(data.items, before)) _tracker.track(key, before, data.items);
  }

  void _syncEntrance(PagedState<T>? data) {
    if (data != null && data.items.isNotEmpty) {
      if (!_initialEntranceConsumed) {
        _initialEntranceConsumed = true;
        _cascadeActive = true;
      }
    } else if (_initialEntranceConsumed) {
      _cascadeActive = false;
    }
  }

  void _gone(Object id) {
    if (mounted && _tracker.drop(id)) setState(() {});
  }

  EdgeInsets _padding(BuildContext context) =>
      widget.padding ?? context.screenPadding;

  Widget _loading(BuildContext context) {
    final item = widget.placeholder;
    if (item == null) return const SkeletonList();
    final underHeader = widget.header != null;
    return AppSkeletonizer(
      child: ListView.separated(
        shrinkWrap: underHeader,
        physics: const NeverScrollableScrollPhysics(),
        padding: underHeader ? EdgeInsets.zero : _padding(context),
        itemCount: PagedListView._skeletonRows,
        separatorBuilder: (_, _) => SizedBox(height: widget.separatorHeight),
        itemBuilder: (context, _) => widget.itemBuilder(context, item),
      ),
    );
  }

  Widget _underHeader(BuildContext context, Widget state) {
    final header = widget.header;
    if (header == null) return state;
    final padding = _padding(context);
    return ListView(
      padding: padding,
      children: [
        header,
        SizedBox(height: padding.top),
        state,
      ],
    );
  }

  Widget _empty(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      if (widget.header case final header?)
        Padding(padding: _padding(context), child: header)
      else
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
        child: EmptyState(
          message: widget.emptyMessage,
          framed: widget.framedEmpty,
        ),
      ),
    ],
  );

  PagingState<int, T> _pagingState(PagedState<T> data, List<T> rows) =>
      PagingState(
        pages: [rows],
        keys: [data.pageNumber],
        hasNextPage: data.hasNextPage,
        isLoading: data.isLoadingMore,
        error: data.loadMoreError,
      );

  Widget _row(BuildContext context, List<T> rows, T item, int index) {
    final key = _key;
    final row = FadeSlideIn(
      index: index,
      child: widget.itemBuilder(context, item),
    );
    if (key == null) return row;
    final id = key(item);
    final hasGap = index < rows.length - 1 || _tracker.isLeaving(id);
    // Keep the row and its bottom separator under one AppRowPresence (halves ticker/widget count).
    return AppRowPresence(
      key: ValueKey(id),
      appearing: _tracker.isArriving(id),
      leaving: _tracker.isLeaving(id),
      onAppeared: () => _tracker.arrived(id),
      onGone: () => _gone(id),
      child: Padding(
        padding: EdgeInsets.only(bottom: hasGap ? widget.separatorHeight : 0),
        child: row,
      ),
    );
  }

  ChildIndexGetter? _indexOfRow(List<T> rows) {
    final key = _key;
    if (key == null) return null;
    final indexes = {for (var i = 0; i < rows.length; i++) key(rows[i]): i};
    return (rowKey) =>
        rowKey is ValueKey<Object> ? indexes[rowKey.value] : null;
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final data = value.shown;
    final rows = data == null ? <T>[] : _tracker.rows(_key, data.items);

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
      return AppStateFade(state: state, child: _underHeader(context, child));
    }

    final isEmpty = data.items.isEmpty;
    return AppStateFade(
      state: isEmpty ? 'empty' : 'list',
      // On first non-empty arrival the rows cascade in themselves — skip double-fading the list.
      animateIncoming: isEmpty || !_cascadeActive,
      child: isEmpty
          ? AppRefresh(onRefresh: widget.onRefresh, child: _empty(context))
          : Column(
              children: [
                AppReveal(
                  child: value.isReloading
                      ? const LinearProgressIndicator(minHeight: 2)
                      : null,
                ),
                Expanded(
                  child: AppRefresh(
                    onRefresh: widget.onRefresh,
                    child: ListEntrance(
                      enabled: _cascadeActive,
                      child: _list(context, data, rows),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _list(BuildContext context, PagedState<T> data, List<T> rows) {
    final padding = _padding(context);
    final keyed = _key != null;
    Widget footer(BuildContext _) =>
        PagedListFooter(data: data, onRetry: widget.onLoadMore);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (widget.header case final header?)
          SliverPadding(
            padding: padding.copyWith(bottom: 0),
            sliver: SliverToBoxAdapter(child: header),
          ),
        SliverPadding(
          padding: padding,
          sliver: PagedSliverList<int, T>.separated(
            state: _pagingState(data, rows),
            fetchNextPage: widget.onLoadMore,
            separatorBuilder: (_, _) => keyed
                ? const SizedBox.shrink()
                : SizedBox(height: widget.separatorHeight),
            builderDelegate: PagedChildBuilderDelegate<T>(
              invisibleItemsThreshold: PagedListView._prefetchRows,
              findChildIndexCallback: _indexOfRow(rows),
              itemBuilder: (context, item, index) =>
                  _row(context, rows, item, index),
              newPageProgressIndicatorBuilder: footer,
              newPageErrorIndicatorBuilder: (context, _) => footer(context),
              noMoreItemsIndicatorBuilder: (_) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}
