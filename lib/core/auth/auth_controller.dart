import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';

/// `AsyncLoading` while the saved token is being read at start-up, then the session or `null`
/// (signed out). The router redirects on this value.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);

/// Shortcuts so widgets do not unwrap the `AsyncValue` themselves.
final currentUserProvider = Provider<AuthUser?>(
  (ref) => ref.watch(authControllerProvider).valueOrNull?.user,
);

final currentRoleProvider = Provider<Role?>(
  (ref) => ref.watch(currentUserProvider)?.role,
);

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.read();
    if (token == null) return null;

    final session = parseJwt(token);
    if (session == null || session.isExpired) {
      await storage.clear();
      return null;
    }
    return session;
  }

  /// Throws [ApiException] on a wrong password, a locked account, no network, etc.; the login
  /// screen shows it. On success the state changes and the router moves on by itself.
  Future<void> login({
    required String username,
    required String password,
  }) async {
    ref.read(subscriptionProvider.notifier).reset();
    final token = await ref
        .read(authRepositoryProvider)
        .login(username: username, password: password);

    final session = parseJwt(token);
    if (session == null || session.isExpired) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    await ref.read(tokenStorageProvider).write(token);
    state = AsyncData(session);
  }

  /// Convenience alias for [login].
  Future<void> signIn({required String username, required String password}) =>
      login(username: username, password: password);

  Future<void> logout() async {
    ref.read(subscriptionProvider.notifier).reset();
    await ref.read(tokenStorageProvider).clear();
    state = const AsyncData(null);
  }

  /// Convenience alias for [logout].
  Future<void> signOut() => logout();

  /// Called by the HTTP client on a 401: the token is no longer accepted.
  void handleUnauthorized() {
    ref.read(subscriptionProvider.notifier).reset();
    if (state.valueOrNull == null) return;
    logout();
  }
}
