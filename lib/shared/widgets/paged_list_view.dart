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
class PagedListView<T> extends StatelessWidget {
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

  static const _skeletonRows = 6;

  /// How many rows before the end the next page is asked for (about a screen of cards).
  static const _prefetchRows = 4;

  Widget _loading(BuildContext context) {
    final item = placeholder;
    if (item == null) return const SkeletonList();
    return AppSkeletonizer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding ?? context.screenPadding,
        itemCount: _skeletonRows,
        separatorBuilder: (_, _) => SizedBox(height: separatorHeight),
        itemBuilder: (context, _) => itemBuilder(context, item),
      ),
    );
  }

  /// [data] as the package's state: one page holding every row loaded so far.
  PagingState<int, T> _pagingState(PagedState<T> data) => PagingState(
    pages: [data.items],
    keys: [data.pageNumber],
    hasNextPage: data.hasNextPage,
    isLoading: data.isLoadingMore,
    error: data.loadMoreError,
  );

  @override
  Widget build(BuildContext context) {
    final data = value.value;

    if (data == null) {
      final (state, child) = value.when(
        loading: () => ('loading', _loading(context)),
        error: (error, _) => (
          'error',
          ErrorState(
            message: errorMessage(context.l10n, error),
            onRetry: onRefresh,
          ),
        ),
        data: (_) => ('loading', const SizedBox.shrink()),
      );
      return AppStateFade(state: state, child: child);
    }

    return AppStateFade(
      state: data.items.isEmpty ? 'empty' : 'list',
      child: AppRefresh(
        onRefresh: onRefresh,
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
                      message: emptyMessage,
                      framed: framedEmpty,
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
                    state: _pagingState(data),
                    fetchNextPage: onLoadMore,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: padding ?? context.screenPadding,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: separatorHeight),
                    builderDelegate: PagedChildBuilderDelegate<T>(
                      invisibleItemsThreshold: _prefetchRows,
                      itemBuilder: (context, item, index) => FadeSlideIn(
                        index: index,
                        child: itemBuilder(context, item),
                      ),
                      newPageProgressIndicatorBuilder: (_) =>
                          PagedListFooter(data: data, onRetry: onLoadMore),
                      newPageErrorIndicatorBuilder: (_, _) =>
                          PagedListFooter(data: data, onRetry: onLoadMore),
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
