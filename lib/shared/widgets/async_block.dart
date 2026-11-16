import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

import 'app_button.dart';
import 'app_card.dart';
import 'skeleton.dart';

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
class AsyncBlock<T> extends StatelessWidget {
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

  bool _isForbidden(Object error) =>
      error is ApiException && error.kind == ApiErrorKind.forbidden;

  @override
  Widget build(BuildContext context) {
    if (value.isLoading) {
      if (skipLoadingOnRefresh && value.hasValue) {
        return _buildData(context, value.requireValue);
      }
      return SkeletonGroup(child: loading);
    }

    if (value.hasError) {
      final error = value.error!;
      if (_isForbidden(error)) return const SizedBox.shrink();
      return BlockErrorCard(onRetry: onRetry);
    }

    if (value.hasValue) {
      return _buildData(context, value.requireValue);
    }

    return SkeletonGroup(child: loading);
  }

  Widget _buildData(BuildContext context, T resolved) {
    if (isEmpty != null && isEmpty!(resolved)) {
      if (isSecondary) return const SizedBox.shrink();
      return BlockEmptyCard(
        icon: emptyIcon,
        message: emptyMessage ?? context.l10n.noData,
      );
    }
    return data(resolved);
  }
}
