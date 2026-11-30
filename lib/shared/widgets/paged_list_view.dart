import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/shared/pagination/paged_state.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/fade_slide_in.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// One list for every paginated screen: skeleton on first load, pull-to-refresh, endless scroll
/// with a spinner or retry row at the end, an empty state, and an error state with retry. While a
/// filter reloads the list, the old rows stay (dimmed) instead of flashing a spinner.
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

  bool _nearEnd(ScrollNotification notification) {
    final metrics = notification.metrics;
    return metrics.maxScrollExtent - metrics.pixels < 320;
  }

  @override
  Widget build(BuildContext context) {
    final data = value.valueOrNull;

    if (data == null) {
      final (state, child) = value.when(
        loading: () => ('loading', const SkeletonList()),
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
      child: RefreshIndicator(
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
            : NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification &&
                      _nearEnd(notification)) {
                    onLoadMore();
                  }
                  return false;
                },
                child: AnimatedOpacity(
                  opacity: value.isLoading ? 0.5 : 1,
                  duration: AppMotion.resolve(context, AppMotion.base),
                  curve: AppMotion.curve,
                  child: ListEntrance(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: padding ?? context.screenPadding,
                      itemCount: data.items.length + 1,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: separatorHeight),
                      itemBuilder: (context, index) {
                        if (index < data.items.length) {
                          return FadeSlideIn(
                            index: index,
                            child: itemBuilder(context, data.items[index]),
                          );
                        }
                        return _Footer(data: data, onRetry: onLoadMore);
                      },
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.data, required this.onRetry});

  final PagedState<dynamic> data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (data.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: AppButton(
          label: context.l10n.retry,
          icon: Icons.refresh,
          variant: AppButtonVariant.outline,
          expanded: false,
          onPressed: onRetry,
        ),
      );
    }
    if (data.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s4),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
