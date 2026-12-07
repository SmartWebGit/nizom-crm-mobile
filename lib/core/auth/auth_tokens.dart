import 'package:nizom_crm_mobile/core/network/api_envelope.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';

/// The pair the server gives on login, refresh and password change (`nizom-docs/api/auth.md`,
/// "пара токенов"): a short access token (JWT, 30 minutes) for every request and a long refresh
/// token (30 days, renewed on every refresh) that buys the next pair.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    this.refreshToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
  });

  /// `data` of `login`, `refresh` and `change-password`. Without both tokens the answer is not
  /// usable: an unknown error.
  factory AuthTokens.fromJson(JsonObject json) {
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    if (access is! String || access.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    if (refresh is! String || refresh.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh,
      accessTokenExpiresAt: parseInstantUtc(json['accessTokenExpiresAt']),
      refreshTokenExpiresAt: parseInstantUtc(json['refreshTokenExpiresAt']),
    );
  }

  /// Goes in `Authorization: Bearer …`.
  final String accessToken;

  /// `null` only for a sign-in saved before the pair existed (one JWT for 3 days): that session
  /// lasts until its token runs out, then the login screen.
  final String? refreshToken;

  /// UTC; `null` when not known.
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  /// The access token runs out within [margin] of [nowUtc] (or already has).
  bool accessExpiresWithin(Duration margin, DateTime nowUtc) {
    final at = accessTokenExpiresAt;
    return at != null && !nowUtc.add(margin).isBefore(at);
  }

  /// There is a refresh token, and it has not run out.
  bool canRefresh(DateTime nowUtc) {
    if (refreshToken == null) return false;
    final at = refreshTokenExpiresAt;
    return at == null || nowUtc.isBefore(at);
  }

  /// For the secure storage; read back with [AuthTokens.fromStorage].
  JsonObject toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'accessTokenExpiresAt': accessTokenExpiresAt?.toIso8601String(),
    'refreshTokenExpiresAt': refreshTokenExpiresAt?.toIso8601String(),
  };

  /// What [toJson] saved; `null` when it is not that (a damaged entry means "signed out").
  static AuthTokens? fromStorage(Object? json) {
    if (json is! JsonObject) return null;
    final access = json['accessToken'];
    if (access is! String || access.isEmpty) return null;
    final refresh = json['refreshToken'];
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh is String && refresh.isNotEmpty ? refresh : null,
      accessTokenExpiresAt: parseInstantUtc(json['accessTokenExpiresAt']),
      refreshTokenExpiresAt: parseInstantUtc(json['refreshTokenExpiresAt']),
    );
  }
}
