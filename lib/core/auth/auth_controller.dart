import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/permissions/role.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';

/// `AsyncLoading` while the saved tokens are being read at start-up, then the session or `null`
/// (signed out). The router redirects on this value.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);

/// Shortcuts so widgets do not unwrap the `AsyncValue` themselves.
final currentUserProvider = Provider<AuthUser?>(
  (ref) => ref.watch(authControllerProvider).value?.user,
);

final currentRoleProvider = Provider<Role?>(
  (ref) => ref.watch(currentUserProvider)?.role,
);

/// Who is signed in. The person and the role come from the access token saved at sign-in; the
/// token itself is kept fresh by `AuthTokenManager` and does not change this state.
class AuthController extends AsyncNotifier<AuthSession?> {
  AuthTokenManager get _tokens => ref.read(authTokenManagerProvider);

  /// No network here: with a live refresh token the app opens at once even when the access token
  /// has run out, and the first request refreshes it (`nizom-docs/api/auth.md`). The login screen
  /// only when there is nothing left to refresh with.
  @override
  Future<AuthSession?> build() async {
    final tokens = await _tokens.read();
    if (tokens == null) return null;

    final session = parseJwt(tokens.accessToken);
    final now = DateTime.now().toUtc();
    if (session == null || (session.isExpired && !tokens.canRefresh(now))) {
      await _tokens.clear();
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
    final tokens = await ref
        .read(authRepositoryProvider)
        .login(username: username, password: password);

    // No expiry check: the server has just issued it, and a phone clock that is off by half an
    // hour must not make signing in impossible.
    final session = parseJwt(tokens.accessToken);
    if (session == null) throw const ApiException(kind: ApiErrorKind.unknown);
    await _tokens.startSession(tokens);
    state = AsyncData(session);
  }

  /// Convenience alias for [login].
  Future<void> signIn({required String username, required String password}) =>
      login(username: username, password: password);

  /// Requests an SMS login code for a parent (`POST /api/parent/auth/send-code`).
  Future<void> sendParentCode(String phone) =>
      ref.read(authRepositoryProvider).sendParentCode(phone);

  /// Signs in a parent using a verified SMS code (`POST /api/parent/auth/verify`).
  Future<void> loginParent({
    required String phone,
    required String code,
  }) async {
    ref.read(subscriptionProvider.notifier).reset();
    final tokens = await ref
        .read(authRepositoryProvider)
        .verifyParentCode(phone: phone, code: code);
    final session = parseJwt(tokens.accessToken);
    if (session == null) throw const ApiException(kind: ApiErrorKind.unknown);
    await _tokens.startSession(tokens);
    state = AsyncData(session);
  }

  /// "Sign out" on this phone: at once, and the server is told in the background
  /// (`POST /api/Account/logout`). Without a network the refresh token simply runs out unused.
  Future<void> logout() async {
    final refreshToken = (await _tokens.read())?.refreshToken;
    await forgetSession();
    if (refreshToken != null) {
      ref.read(authRepositoryProvider).logout(refreshToken).ignore();
    }
  }

  /// Convenience alias for [logout].
  Future<void> signOut() => logout();

  /// Ends the session on this phone without telling the server: it already knows (the refresh
  /// token is dead, or "sign out on all devices" revoked it).
  Future<void> forgetSession() async {
    ref.read(subscriptionProvider.notifier).reset();
    await _tokens.clear();
    state = const AsyncData(null);
  }

  /// Called by the HTTP client when the session is over: the refresh token was revoked or ran
  /// out, or a fresh access token is still refused.
  void handleUnauthorized() {
    ref.read(subscriptionProvider.notifier).reset();
    if (state.value == null) return;
    forgetSession();
  }
}
