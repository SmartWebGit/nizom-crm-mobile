import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

/// The token pair lives in the platform keystore (Android Keystore / iOS Keychain), never in
/// SharedPreferences. Kept in memory after the first read: the interceptor asks on every request.
/// Both tokens are one entry, so a refresh never leaves a new access token next to an old refresh.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'auth_tokens';

  /// Where the single JWT lived before the pair (2026-12-07). Read once, so a phone that updates
  /// the app stays signed in until that token runs out.
  static const _legacyKey = 'auth_token';

  final FlutterSecureStorage _storage;
  AuthTokens? _cached;
  bool _loaded = false;

  Future<AuthTokens?> read() async {
    if (!_loaded) await reload();
    return _cached;
  }

  /// Reads the keystore again, past the memory copy.
  Future<AuthTokens?> reload() async {
    _cached = _decode(await _storage.read(key: _key)) ?? await _readLegacy();
    _loaded = true;
    return _cached;
  }

  Future<void> write(AuthTokens tokens) async {
    _cached = tokens;
    _loaded = true;
    await _storage.write(key: _key, value: jsonEncode(tokens.toJson()));
    await _storage.delete(key: _legacyKey);
  }

  Future<void> clear() async {
    _cached = null;
    _loaded = true;
    await _storage.delete(key: _key);
    await _storage.delete(key: _legacyKey);
  }

  Future<AuthTokens?> _readLegacy() async {
    final token = await _storage.read(key: _legacyKey);
    if (token == null || token.isEmpty) return null;
    return AuthTokens(
      accessToken: token,
      accessTokenExpiresAt: parseJwt(token)?.expiresAt,
    );
  }

  static AuthTokens? _decode(String? value) {
    if (value == null) return null;
    try {
      return AuthTokens.fromStorage(jsonDecode(value));
    } on FormatException {
      return null;
    }
  }
}
