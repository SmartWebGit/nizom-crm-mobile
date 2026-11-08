import 'package:dio/dio.dart';

enum ApiErrorKind {
  noConnection,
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
  });

  /// Looks at the response the way the web's axios interceptor does.
  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    if (response == null) {
      return const ApiException(kind: ApiErrorKind.noConnection);
    }

    final status = response.statusCode;
    final body = response.data;
    final code = body is Map ? body['code']?.toString() : null;
    final message = body is Map
        ? (body['message'] ?? body['error'])?.toString()
        : null;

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
    );
  }

  final ApiErrorKind kind;
  final int? statusCode;

  /// Backend error `code`, e.g. `ACCOUNT_LOCKED_OUT`.
  final String? code;

  /// Backend text. It is Tajik only, so the UI shows it only where the web does too.
  final String? serverMessage;

  @override
  String toString() => 'ApiException($kind, status: $statusCode, code: $code)';
}

/// Runs a request and converts transport errors to [ApiException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiException.fromDio(error);
  }
}
