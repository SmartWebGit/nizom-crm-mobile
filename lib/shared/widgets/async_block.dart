import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Compact error card rendered inside a multi-block screen so one failed request does not blank
/// out the rest of the screen.
class BlockErrorCard extends StatelessWidget {
  const BlockErrorCard({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = message ?? l10n.blockLoadError;

    return AppCard(
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error, size: 20),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppSpacing.s2),
            AppButton(
              label: l10n.retry,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              expanded: false,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact single-line empty card for a primary block inside a multi-block screen.
class BlockEmptyCard extends StatelessWidget {
  const BlockEmptyCard({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: scheme.onSurfaceVariant, size: 20),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders one independent section of a screen from an [AsyncValue]:
/// - loading: [loading] skeleton wrapped in [SkeletonGroup] (or stale data on pull-to-refresh)
/// - 403 forbidden: hidden completely without an error banner
/// - other errors: [BlockErrorCard] with retry (for both primary and secondary blocks)
/// - empty: [SizedBox.shrink] when [isSecondary] is true, or [BlockEmptyCard] for primary blocks
///
/// When transitioning from a skeleton to resolved content, fades the content in over
/// [AppMotion.base] (respecting [MediaQuery.disableAnimationsOf]).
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
    this.emptyIcon = Icons.inbox_outlined,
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

class _AsyncBlockState<T> extends State<AsyncBlock<T>> {
  bool _sawSkeleton = false;

  bool _isForbidden(Object error) =>
      error is ApiException && error.kind == ApiErrorKind.forbidden;

  @override
  Widget build(BuildContext context) {
    final value = widget.value;

    if (value.isLoading) {
      if (widget.skipLoadingOnRefresh && value.hasValue) {
        return _wrapFade(
          key: const ValueKey('data'),
          child: _buildData(context, value.requireValue),
        );
      }
      _sawSkeleton = true;
      return SkeletonGroup(child: widget.loading);
    }

    if (value.hasError) {
      final error = value.error!;
      if (_isForbidden(error)) return const SizedBox.shrink();
      return _wrapFade(
        key: const ValueKey('error'),
        child: BlockErrorCard(onRetry: widget.onRetry),
      );
    }

    if (value.hasValue) {
      final resolved = value.requireValue;
      if (widget.isEmpty != null && widget.isEmpty!(resolved)) {
        if (widget.isSecondary) return const SizedBox.shrink();
        return _wrapFade(
          key: const ValueKey('empty'),
          child: BlockEmptyCard(
            icon: widget.emptyIcon,
            message: widget.emptyMessage ?? context.l10n.noData,
          ),
        );
      }
      return _wrapFade(
        key: const ValueKey('data'),
        child: _buildData(context, resolved),
      );
    }

    _sawSkeleton = true;
    return SkeletonGroup(child: widget.loading);
  }

  Widget _wrapFade({required Key key, required Widget child}) {
    if (!_sawSkeleton) return child;
    return _FadeInOnAppear(key: key, child: child);
  }

  Widget _buildData(BuildContext context, T resolved) => widget.data(resolved);
}

class _FadeInOnAppear extends StatefulWidget {
  const _FadeInOnAppear({super.key, required this.child});

  final Widget child;

  @override
  State<_FadeInOnAppear> createState() => _FadeInOnAppearState();
}

class _FadeInOnAppearState extends State<_FadeInOnAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final duration = AppMotion.resolve(context, AppMotion.base);
    _controller.duration = duration;
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
