import 'dart:async';

import 'package:dio/dio.dart';

/// Retries idempotent `GET` requests once after a short delay on transient transport failures
/// (timeouts or connection drops). Never retries mutations or HTTP responses (4xx/5xx).
class GetRetryInterceptor extends Interceptor {
  GetRetryInterceptor({
    required this.dio,
    this.maxRetries = 1,
    this.delay = const Duration(milliseconds: 400),
  });

  static const _attemptKey = '_getRetryAttempt';

  final Dio dio;
  final int maxRetries;
  final Duration delay;

  static bool _isTransient(DioException err) =>
      err.response == null &&
      (err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout ||
          err.type == DioExceptionType.connectionError);

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (options.method.toUpperCase() != 'GET' ||
        !_isTransient(err) ||
        attempt >= maxRetries) {
      return handler.next(err);
    }
    await Future<void>.delayed(delay);
    if (options.cancelToken?.isCancelled ?? false) {
      return handler.next(err);
    }
    final nextOptions = options.copyWith(
      extra: {...options.extra, _attemptKey: attempt + 1},
    );
    try {
      final response = await dio.fetch<dynamic>(nextOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.reject(retryError);
    }
  }
}
