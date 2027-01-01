import 'dart:convert';

import 'package:dio/dio.dart';

enum ApiErrorKind {
  noConnection,
  timeout,
  badRequest,
  unauthorized,
  subscriptionSuspended,
  forbidden,
  notFound,
  validation,
  tooManyRequests,
  server,
  badGateway,
  serviceUnavailable,
  unknown,
}

/// Every failed request surfaces as this, so screens never see `DioException`.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    this.statusCode,
    this.code,
    this.serverMessage,
    this.errors,
    this.data,
  });

  /// Looks at the response the way the web's axios interceptor does.
  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    if (response == null) {
      final isTimeout =
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout;
      return ApiException(
        kind: isTimeout ? ApiErrorKind.timeout : ApiErrorKind.noConnection,
      );
    }

    final status = response.statusCode;
    final body = _decodeBody(response.data);
    final code = body is Map ? body['code']?.toString() : null;
    final message = body is Map
        ? (body['message'] ?? body['error'])?.toString()
        : null;

    final rawErrors = body is Map ? body['errors'] : null;
    Map<String, List<String>>? errors;
    if (rawErrors is Map) {
      errors = {};
      for (final entry in rawErrors.entries) {
        final k = entry.key.toString();
        final v = entry.value;
        if (v is List) {
          errors[k] = v.map((e) => e.toString()).toList();
        } else if (v != null) {
          errors[k] = [v.toString()];
        }
      }
    }

    final ApiErrorKind kind;
    if (status == 402 && code == 'SUBSCRIPTION_SUSPENDED') {
      kind = ApiErrorKind.subscriptionSuspended;
    } else {
      kind = switch (status) {
        400 => ApiErrorKind.badRequest,
        401 => ApiErrorKind.unauthorized,
        403 => ApiErrorKind.forbidden,
        404 => ApiErrorKind.notFound,
        422 => ApiErrorKind.validation,
        429 => ApiErrorKind.tooManyRequests,
        500 => ApiErrorKind.server,
        502 => ApiErrorKind.badGateway,
        503 => ApiErrorKind.serviceUnavailable,
        _ => ApiErrorKind.unknown,
      };
    }
    return ApiException(
      kind: kind,
      statusCode: status,
      code: code,
      serverMessage: message,
      errors: errors,
      data: body is Map ? body['data'] : null,
    );
  }

  final ApiErrorKind kind;
  final int? statusCode;

  /// Backend error `code`, e.g. `ACCOUNT_LOCKED_OUT`.
  final String? code;

  /// Backend text. It is Tajik only, so the UI shows it only where the web does too.
  final String? serverMessage;

  /// Per-field validation errors from 400/422 responses (e.g. `{ "Amount": ["Must be positive"] }`).
  final Map<String, List<String>>? errors;

  /// The `data` of the error body, as it came. A few errors carry details there, e.g.
  /// `MENTOR_TIME_CONFLICT` lists the clashing lessons (see `mentor_conflict.dart`).
  final Object? data;

  /// Nobody knows whether the request worked: no answer came at all, or a proxy answered in the
  /// server's place (502 and up). Money without an `Idempotency-Key` is checked before a repeat.
  bool get isAnswerLost =>
      kind == ApiErrorKind.noConnection ||
      kind == ApiErrorKind.timeout ||
      (statusCode ?? 0) >= 502;

  @override
  String toString() =>
      'ApiException($kind, status: $statusCode, code: $code, errors: $errors)';
}

/// Runs a request and converts transport errors to [ApiException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiException.fromDio(error);
  }
}

/// An error answer of a file request comes as bytes (`ResponseType.bytes`): read it as the JSON
/// object it is. Anything else stays as it was.
Object? _decodeBody(Object? body) {
  if (body is! List<int>) return body;
  try {
    return jsonDecode(utf8.decode(body));
  } on Object {
    return null;
  }
}
