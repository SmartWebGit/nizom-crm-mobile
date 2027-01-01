import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Renders one independent section of a screen from an [AsyncValue]:
/// - loading: [loading] skeleton wrapped in [SkeletonGroup] (or stale data on pull-to-refresh)
/// - 403 forbidden: hidden completely without an error banner
/// - other errors: [BlockErrorCard] with retry (for both primary and secondary blocks)
/// - empty: [SizedBox.shrink] when [isSecondary] is true, or [BlockEmptyCard] for primary blocks
///
/// When transitioning from a skeleton to resolved content, fades the content in smoothly over
/// [AppMotion.base] with [AppMotion.enter] (respecting [MediaQuery.disableAnimationsOf]).
class AsyncBlock<T> extends StatefulWidget {
  const AsyncBlock({
    super.key,
    required this.value,
    required this.loading,
    required this.data,
    this.onRetry,
    this.isEmpty,
    this.isSecondary = false,
    this.emptyMessage,
    this.emptyIcon = LucideIcons.inbox,
    this.skipLoadingOnRefresh = true,
  });

  final AsyncValue<T> value;
  final Widget loading;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final bool isSecondary;
  final String? emptyMessage;
  final IconData emptyIcon;
  final bool skipLoadingOnRefresh;

  @override
  State<AsyncBlock<T>> createState() => _AsyncBlockState<T>();
}

class _AsyncBlockState<T> extends State<AsyncBlock<T>>
    with SingleTickerProviderStateMixin {
  bool _sawSkeleton = false;
  String? _lastResolvedState;
  AnimationController? _fade;
  CurvedAnimation? _opacity;

  bool _isForbidden(Object error) =>
      error is ApiException && error.kind == ApiErrorKind.forbidden;

  @override
  void dispose() {
    _opacity?.dispose();
    _fade?.dispose();
    super.dispose();
  }

  Widget _wrapFade({required String state, required Widget child}) {
    if (!_sawSkeleton) return child;
    final reduced = AppMotion.reduced(context);
    var controller = _fade;
    if (controller == null) {
      controller = _fade = AnimationController(
        vsync: this,
        duration: AppMotion.base,
        value: reduced ? 1 : 0,
      );
      _opacity = CurvedAnimation(parent: controller, curve: AppMotion.enter);
    }
    if (_lastResolvedState != state) {
      _lastResolvedState = state;
      if (reduced) {
        controller.value = 1;
      } else {
        controller.forward(from: 0);
      }
    }
    return FadeTransition(opacity: _opacity!, child: child);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;

    if (value.isLoading) {
      if (widget.skipLoadingOnRefresh && value.hasValue) {
        return _wrapFade(state: 'data', child: widget.data(value.requireValue));
      }
      _fade?.stop();
      _sawSkeleton = true;
      _lastResolvedState = null;
      return SkeletonGroup(child: widget.loading);
    }

    if (value.hasError) {
      final error = value.error!;
      if (_isForbidden(error)) return const SizedBox.shrink();
      return _wrapFade(
        state: 'error',
        child: BlockErrorCard(
          message: errorMessage(context.l10n, error),
          onRetry: widget.onRetry,
        ),
      );
    }

    if (value.hasValue) {
      final resolved = value.requireValue;
      if (widget.isEmpty != null && widget.isEmpty!(resolved)) {
        if (widget.isSecondary) return const SizedBox.shrink();
        return _wrapFade(
          state: 'empty',
          child: BlockEmptyCard(
            icon: widget.emptyIcon,
            message: widget.emptyMessage ?? context.l10n.noData,
          ),
        );
      }
      return _wrapFade(state: 'data', child: widget.data(resolved));
    }

    _sawSkeleton = true;
    _lastResolvedState = null;
    return SkeletonGroup(child: widget.loading);
  }
}
