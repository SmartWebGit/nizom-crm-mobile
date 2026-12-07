import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/auth/auth_token_manager.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';

/// Puts a fresh access token on every request; on a 401 refreshes the pair and repeats the
/// request once. Only a dead refresh token (or a second 401 with a fresh one: the person was
/// switched off) ends the session; a server that cannot be reached fails just this request.
/// Same job as the web's `token-refresh.ts` (`nizom-docs/api/auth.md`).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._tokens,
    required this._onSessionExpired,
    required this._retry,
  });

  /// Set on the repeated request, so its own 401 is not refreshed again.
  static const retriedExtraKey = 'authRetriedAfterRefresh';

  /// Backend `code` of a 401 that names a dead sign-in (`POST /api/devices` with a revoked refresh
  /// token): a refresh cannot help, the session is over (`nizom-docs/api/push.md`, "Ошибки").
  static const refreshTokenInvalidCode = 'REFRESH_TOKEN_INVALID';

  /// The session a request was sent in (`AuthTokenManager.generation`). A 401 that comes back
  /// after a sign-out or a sign-in as someone else is not repeated with the new person's token.
  static const generationExtraKey = 'authGeneration';

  final AuthTokenManager _tokens;
  final void Function() _onSessionExpired;
  final Future<Response<dynamic>> Function(RequestOptions options) _retry;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token;
    try {
      token = await _tokens.freshAccessToken();
    } on SessionExpiredException {
      _onSessionExpired();
      // Not sent: without a session the server would only answer 401.
      return handler.reject(
        DioException(
          requestOptions: options,
          response: Response<Object?>(requestOptions: options, statusCode: 401),
          type: DioExceptionType.badResponse,
        ),
      );
    }
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    options.extra[generationExtraKey] ??= _tokens.generation;
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    final options = err.requestOptions;
    if (options.extra[generationExtraKey] != _tokens.generation) {
      return handler.next(err);
    }
    if (options.extra[retriedExtraKey] == true ||
        _code(err.response?.data) == refreshTokenInvalidCode) {
      _onSessionExpired();
      return handler.next(err);
    }

    final String accessToken;
    try {
      accessToken = (await _tokens.refreshAfter(_bearer(options))).accessToken;
    } on SessionExpiredException {
      _onSessionExpired();
      return handler.next(err);
    } on SessionChangedException {
      return handler.next(err);
    } on ApiException {
      return handler.next(err);
    }

    final data = options.data;
    final repeat = options.copyWith(
      // A multipart body can be sent only once: repeat a copy of it.
      data: data is FormData ? data.clone() : data,
      headers: {...options.headers, 'Authorization': 'Bearer $accessToken'},
      extra: {...options.extra, retriedExtraKey: true},
    );
    try {
      handler.resolve(await _retry(repeat));
    } on DioException catch (retryError) {
      // The repeat already went through every interceptor: do not run them twice.
      handler.reject(retryError);
    }
  }

  static Object? _code(Object? body) => body is Map ? body['code'] : null;

  static String? _bearer(RequestOptions options) {
    final header = options.headers['Authorization']?.toString();
    if (header == null || !header.startsWith('Bearer ')) return null;
    return header.substring('Bearer '.length);
  }
}
