import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/auth/auth_repository.dart';
import 'package:nizom_crm_mobile/core/auth/auth_tokens.dart';
import 'package:nizom_crm_mobile/core/auth/token_storage.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

final authTokenManagerProvider = Provider<AuthTokenManager>(
  (ref) => AuthTokenManager(
    storage: ref.watch(tokenStorageProvider),
    refresh: (token) => ref.read(authRepositoryProvider).refresh(token),
  ),
);

/// The refresh token is dead (revoked, expired, reused): the only outcome that sends the person to
/// the login screen.
class SessionExpiredException implements Exception {
  const SessionExpiredException();
}

/// The person signed out (or in as someone else) while a refresh was on its way: its answer
/// belongs to a session that is gone and is thrown away. Nothing to end, nothing to repeat.
class SessionChangedException implements Exception {
  const SessionChangedException();
}

/// Backend `code`s of `POST /api/Account/refresh`.
abstract final class RefreshErrorCodes {
  /// `409`: this token was exchanged by another request a moment ago. Pick up the new pair; never
  /// send the old token again (after 30 s that is `REFRESH_TOKEN_REUSED` and the sign-in is gone).
  static const alreadyRotated = 'REFRESH_TOKEN_ALREADY_ROTATED';
}

/// Keeps the access token fresh the way `nizom-docs/api/auth.md` ("Как фронту обновлять токен")
/// asks: refresh when it runs out within a minute or a request got a 401, and only one refresh at
/// a time for all requests (the others wait for it), since a refresh token sent twice ends the
/// sign-in. Same rules as the web's `token-refresh.ts`.
class AuthTokenManager {
  AuthTokenManager({
    required this._storage,
    required this._refresh,
    DateTime Function()? now,
    Future<void> Function(Duration duration)? delay,
  }) : _now = now ?? (() => DateTime.now().toUtc()),
       _delay = delay ?? Future<void>.delayed;

  /// Refresh before a request when the access token has less than this left.
  static const expiryMargin = Duration(minutes: 1);

  /// After a `409 ALREADY_ROTATED`: look for the new pair this often, this many times (~30 s).
  static const rotationPoll = Duration(seconds: 1);
  static const rotationPolls = 30;

  /// `429` (limit per IP): the token was not exchanged, so try it again after these pauses.
  static const rateLimitDelays = [Duration(seconds: 5), Duration(seconds: 15)];

  /// No answer to the exchange (dropped connection, timeout): the server may have rotated the
  /// token and lost the new pair with the answer. Within 30 s of that exchange it gives the same
  /// token a new pair (`nizom-docs/changes/2026-12-07-refresh-grace-reissue.md`), so send the same
  /// token again after these pauses, while less than [lostAnswerWindow] has passed since the
  /// first try. Later the server takes the old token for a stolen one: keep the session and let
  /// the next refresh find out.
  static const lostAnswerRetryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 3),
  ];
  static const lostAnswerWindow = Duration(seconds: 25);

  final TokenStorage _storage;
  final Future<AuthTokens> Function(String refreshToken) _refresh;
  final DateTime Function() _now;
  final Future<void> Function(Duration duration) _delay;

  Future<AuthTokens>? _inFlight;

  /// When this phone last got a pair. With a clock that runs fast every token looks "about to run
  /// out"; no early refresh within a minute of the last one keeps that from refreshing on every
  /// request (a real expiry still comes back as a 401).
  DateTime? _lastRefreshAt;

  /// The refresh token whose exchange got no answer even after [lostAnswerRetryDelays]: the
  /// server may have rotated it, and the new pair is lost with the answer.
  String? _lostAnswerFor;

  /// Goes up on every sign-in and sign-out. A refresh or a request that started under another
  /// number belongs to a session that is gone.
  int get generation => _generation;
  int _generation = 0;

  Future<AuthTokens?> read() => _storage.read();

  /// After login: a new session.
  Future<void> startSession(AuthTokens tokens) async {
    _generation++;
    await save(tokens);
  }

  /// A new pair for the same session (refresh, password change).
  Future<void> save(AuthTokens tokens) async {
    _lastRefreshAt = _now();
    await _storage.write(tokens);
  }

  Future<void> clear() async {
    _generation++;
    await _storage.clear();
  }

  /// The access token to send now, refreshed first when it runs out within [expiryMargin].
  /// Throws [SessionExpiredException] when the session is over. If the server cannot be
  /// reached, the current token goes out and a 401 tries again later.
  Future<String?> freshAccessToken() async {
    final tokens = await _storage.read();
    if (tokens == null) return null;
    if (!_shouldRefreshEarly(tokens)) return tokens.accessToken;
    try {
      return (await refreshAfter(tokens.accessToken)).accessToken;
    } on ApiException {
      return tokens.accessToken;
    } on SessionChangedException {
      return (await _storage.read())?.accessToken;
    }
  }

  /// A fresh pair for a request that was sent with [usedAccess] and got a 401 (or was about to
  /// run out). Requests at the same time share one refresh. Throws [SessionExpiredException] when
  /// the session is over, [SessionChangedException] when it ended meanwhile, or the
  /// [ApiException] of the refresh when the server could not be reached: the session may well be
  /// alive then.
  Future<AuthTokens> refreshAfter(String? usedAccess) {
    return _inFlight ??= _exchange(usedAccess).whenComplete(() {
      _inFlight = null;
    });
  }

  bool _shouldRefreshEarly(AuthTokens tokens) {
    final now = _now();
    if (!tokens.canRefresh(now)) return false;
    if (!tokens.accessExpiresWithin(expiryMargin, now)) return false;
    return !_refreshedRecently();
  }

  bool _refreshedRecently() {
    final last = _lastRefreshAt;
    return last != null && _now().difference(last) < expiryMargin;
  }

  Future<AuthTokens> _exchange(String? usedAccess) async {
    final generation = _generation;
    final current = await _storage.read();
    if (current == null) throw const SessionExpiredException();
    // Someone refreshed while this request was on its way: its token is already old. (A pair
    // got within the last minute counts as fresh even if a fast phone clock says otherwise.)
    if (current.accessToken != usedAccess &&
        (!current.accessExpiresWithin(expiryMargin, _now()) ||
            _refreshedRecently())) {
      return current;
    }
    final refreshToken = current.refreshToken;
    if (refreshToken == null || !current.canRefresh(_now())) {
      throw const SessionExpiredException();
    }

    final startedAt = _now();
    var rateLimited = 0;
    var lostAnswers = 0;
    var rotatedRetried = false;
    while (true) {
      try {
        final tokens = await _refresh(refreshToken);
        if (generation != _generation) throw const SessionChangedException();
        await save(tokens);
        _lostAnswerFor = null;
        return tokens;
      } on ApiException catch (error) {
        if (generation != _generation) throw const SessionChangedException();
        if (error.kind == ApiErrorKind.noConnection ||
            error.kind == ApiErrorKind.timeout) {
          // The window counts to the moment the repeat goes out, pause included.
          if (lostAnswers < lostAnswerRetryDelays.length &&
              _now().difference(startedAt) +
                      lostAnswerRetryDelays[lostAnswers] <
                  lostAnswerWindow) {
            await _delay(lostAnswerRetryDelays[lostAnswers++]);
            continue;
          }
          _lostAnswerFor = refreshToken;
          rethrow;
        }
        if (error.statusCode == 409 &&
            error.code == RefreshErrorCodes.alreadyRotated) {
          // A race (the lost exchange may still be running on the server): within its 30 s
          // window the same token gets a pair.
          if (!rotatedRetried) {
            rotatedRetried = true;
            continue;
          }
          // This phone's own exchange went through but its answer was lost: the new pair is
          // gone, and the old token must not be sent again. Nothing to wait for.
          if (lostAnswers > 0 || refreshToken == _lostAnswerFor) {
            throw const SessionExpiredException();
          }
          return _waitForRotation(refreshToken);
        }
        if (error.kind == ApiErrorKind.tooManyRequests &&
            rateLimited < rateLimitDelays.length) {
          await _delay(rateLimitDelays[rateLimited++]);
          continue;
        }
        // 401 INVALID / REUSED, or 400 for a malformed token: it will never work again.
        if (error.statusCode == 401 || error.statusCode == 400) {
          throw const SessionExpiredException();
        }
        rethrow;
      }
    }
  }

  /// Another part of the app (a background task) exchanged [sentRefreshToken]: wait for the pair
  /// it stores. Never retry with the old token. The app has no such task yet: this is for push
  /// (`nizom-docs/tasks/2026-12-07-push-mobile.md`), which may refresh from the background.
  Future<AuthTokens> _waitForRotation(String sentRefreshToken) async {
    for (var poll = 0; poll < rotationPolls; poll++) {
      final current = await _storage.reload();
      if (current == null) throw const SessionExpiredException();
      if (current.refreshToken != sentRefreshToken) return current;
      await _delay(rotationPoll);
    }
    throw const SessionExpiredException();
  }
}
