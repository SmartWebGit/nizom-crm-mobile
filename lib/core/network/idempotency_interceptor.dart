import 'package:dio/dio.dart';

import 'package:nizom_crm_mobile/core/network/idempotency.dart';

/// Interceptor that handles auto-retries for idempotent requests, network connection drops,
/// and concurrent wallet updates (matches `retryIdempotentRequest` and `getRetryDelay`
/// in web's `app/lib/idempotency.ts`).
///
/// Rules:
/// - Maximum 3 attempts (`maxIdempotencyAttempts = 3`).
/// - Request cancelled (`DioExceptionType.cancel`): NEVER retried.
/// - Lost connection / timeout (`error.response == null`): retried ONLY for requests with
///   an `Idempotency-Key` header, with linear backoff `1000 * attempt` ms. Requests without
///   a key are NOT retried on network loss.
/// - 409 `IDEMPOTENCY_IN_PROGRESS`: wait 1000 ms before retrying (only if `Idempotency-Key` is present).
/// - 409 `CONCURRENT_UPDATE`: wait 500 ms before retrying (with key or `retryOnConcurrentUpdate`).
/// - Other error responses (400, 401, 402, 403, 404, 500, etc.): NOT retried.
class IdempotencyInterceptor extends Interceptor {
  IdempotencyInterceptor({required this.dio, this.delayFn});

  final Dio dio;

  /// Optional delay hook for testing without real-time delays.
  final Future<void> Function(Duration duration)? delayFn;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Request explicitly cancelled: NEVER retry
    if (err.type == DioExceptionType.cancel) {
      handler.next(err);
      return;
    }

    final requestOptions = err.requestOptions;
    final hasKey =
        requestOptions.headers.containsKey(idempotencyHeader) &&
        requestOptions.headers[idempotencyHeader]
                ?.toString()
                .trim()
                .isNotEmpty ==
            true;
    final retryOnConcurrentUpdate =
        requestOptions.extra[retryOnConcurrentUpdateExtraKey] == true;

    if (!hasKey && !retryOnConcurrentUpdate) {
      handler.next(err);
      return;
    }

    final currentAttempt =
        (requestOptions.extra[idempotentAttemptExtraKey] as int?) ?? 1;
    if (currentAttempt >= maxIdempotencyAttempts) {
      handler.next(err);
      return;
    }

    final response = err.response;
    int? delayMs;

    if (response == null) {
      // No answer (connection error, connection timeout, receive timeout):
      // Unknown whether the server received it — safe to repeat ONLY with the same key.
      if (hasKey) {
        delayMs = networkRetryDelayMs * currentAttempt;
      }
    } else if (response.statusCode == 409) {
      final data = response.data;
      final code = data is Map ? data['code']?.toString() : null;

      if (code == 'IDEMPOTENCY_IN_PROGRESS') {
        if (hasKey) {
          delayMs = idempotencyInProgressDelayMs;
        }
      } else if (code == 'CONCURRENT_UPDATE') {
        delayMs = concurrentUpdateDelayMs;
      }
    }

    if (delayMs == null) {
      handler.next(err);
      return;
    }

    final duration = Duration(milliseconds: delayMs);
    if (delayFn != null) {
      await delayFn!(duration);
    } else {
      await Future<void>.delayed(duration);
    }

    requestOptions.extra[idempotentAttemptExtraKey] = currentAttempt + 1;

    try {
      final res = await dio.fetch(requestOptions);
      handler.resolve(res);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    } on Object {
      // The retry itself failed in an unexpected way: report the original error.
      handler.next(err);
    }
  }
}
