import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';

/// Token storage in memory, for tests without the platform keystore. [onDisk] is what another
/// part of the app could have written behind this copy's back; [reload] picks it up.
class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage([this.tokens]) : onDisk = tokens;

  AuthTokens? tokens;
  AuthTokens? onDisk;
  int writes = 0;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<AuthTokens?> reload() async => tokens = onDisk;

  @override
  Future<void> write(AuthTokens value) async {
    writes++;
    tokens = onDisk = value;
  }

  @override
  Future<void> clear() async => tokens = onDisk = null;
}

/// A pair whose access token runs out [accessIn] from now.
AuthTokens tokenPair(
  String name, {
  Duration accessIn = const Duration(minutes: 30),
  Duration refreshIn = const Duration(days: 30),
}) {
  final now = DateTime.now().toUtc();
  return AuthTokens(
    accessToken: 'access-$name',
    refreshToken: 'refresh-$name',
    accessTokenExpiresAt: now.add(accessIn),
    refreshTokenExpiresAt: now.add(refreshIn),
  );
}
