import 'dart:math';

import 'package:dio/dio.dart';

const String idempotencyHeader = 'Idempotency-Key';

/// The error `code` of a 422 for a key already used with another body: the form drops its key and
/// the next press gets a new one (`app/hooks/useIdempotencyKey.ts` on the web).
const String idempotencyKeyReusedCode = 'IDEMPOTENCY_KEY_REUSED';

/// Key stored in [RequestOptions.extra] when a request should be retried on 409 CONCURRENT_UPDATE
/// even without an [idempotencyHeader] (e.g. for discounts).
const String retryOnConcurrentUpdateExtraKey = 'retryOnConcurrentUpdate';

/// Key stored in [RequestOptions.extra] tracking how many attempts have been made.
const String idempotentAttemptExtraKey = 'idempotentAttempt';

const int maxIdempotencyAttempts = 3;

/// Delays matching `app/lib/idempotency.ts` in web.
const int idempotencyInProgressDelayMs = 1000;
const int concurrentUpdateDelayMs = 500;
const int networkRetryDelayMs = 1000;

final Random _secureRandom = Random.secure();

/// Generates an RFC 4122 version 4 UUID using [Random.secure] without any third-party packages.
/// Format: `xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx` where `y` is 8, 9, a, or b.
String createIdempotencyKey() {
  final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
  // version 4
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  // variant 1 (RFC 4122)
  bytes[8] = (bytes[8] & 0x3f) | 0x80;

  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
}

/// Request options marking a request as idempotent with the given key.
/// Created once per user action by the screen/controller, NOT by repositories.
Options withIdempotencyKey(String key, {Options? baseOptions}) {
  final options = baseOptions ?? Options();
  final headers = Map<String, dynamic>.from(options.headers ?? {});
  headers[idempotencyHeader] = key;
  return options.copyWith(headers: headers);
}

/// Request options marking a request to be retried on 409 CONCURRENT_UPDATE
/// without an [idempotencyHeader] (matches `withConcurrentUpdateRetry` in web).
Options withConcurrentUpdateRetry({Options? baseOptions}) {
  final options = baseOptions ?? Options();
  final extra = Map<String, dynamic>.from(options.extra ?? {});
  extra[retryOnConcurrentUpdateExtraKey] = true;
  return options.copyWith(extra: extra);
}
