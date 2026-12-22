import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';

/// Server texts come in the request's language (`Accept-Language`), so what was loaded before a
/// language switch is in the old one. It watches which loaded data is held, to ask for all of it
/// again (the web's `invalidateQueries`). The session is left alone.
final class LanguageRefetch extends ProviderObserver {
  final _held = <ProviderBase<Object?>>{};

  void _keep(ProviderObserverContext context, Object? value) {
    if (value is AsyncValue && context.provider != authControllerProvider) {
      _held.add(context.provider);
    }
  }

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) =>
      _keep(context, value);

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) => _keep(context, newValue);

  @override
  void didDisposeProvider(ProviderObserverContext context) =>
      _held.remove(context.provider);

  /// Reloads everything held; a screen keeps its old data until the new one comes.
  void refetch(ProviderContainer container) {
    for (final provider in _held.toList()) {
      container.invalidate(provider);
    }
  }
}

/// The observer of the running app: `main()` gives the same object to the `ProviderScope`.
final languageRefetchProvider = Provider<LanguageRefetch>(
  (ref) => LanguageRefetch(),
);
