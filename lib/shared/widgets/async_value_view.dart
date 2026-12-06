import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_state_fade.dart';
import 'package:nizom_crm_mobile/shared/widgets/error_state.dart';

/// Renders the three states of an [AsyncValue] the same way on every screen: [loading] (a
/// spinner by default), an [ErrorState] with retry, and [data]. A change of state cross-fades
/// ([AppStateFade]), so the content does not pop in after the skeleton.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  /// Shown while loading, e.g. a `SkeletonList`.
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final (state, child) = value.when(
      data: (resolved) => ('data', data(resolved)),
      loading: () => (
        'loading',
        loading ?? const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => (
        'error',
        ErrorState(
          message: errorMessage(context.l10n, error),
          onRetry: onRetry,
        ),
      ),
    );
    return AppStateFade(state: state, child: child);
  }
}
