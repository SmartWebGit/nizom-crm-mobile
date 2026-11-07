import 'package:dio/dio.dart';

/// Adds the JWT to every request and reports a 401 (token expired or revoked) so the app can sign
/// the user out. Same job as the request/response interceptors in the web's `client.ts`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Future<String?> Function() readToken, required void Function() onUnauthorized})
    : _readToken = readToken,
      _onUnauthorized = onUnauthorized;

  final Future<String?> Function() _readToken;
  final void Function() _onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _readToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) _onUnauthorized();
    handler.next(err);
  }
}
