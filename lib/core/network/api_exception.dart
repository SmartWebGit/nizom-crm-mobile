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
    this.errors,
    this.data,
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

  @override
  String toString() =>
      'ApiException($kind, status: $statusCode, code: $code, errors: $errors)';
}

/// Converts PascalCase DTO field names (e.g. `Amount`, `StartDate`)
/// to form field names in camelCase (`amount`, `startDate`), matching
/// `app/lib/http.ts` (`setBadRequestErrors`) in web.
String _pascalToCamelCase(String key) {
  if (key.isEmpty) return key;
  return key[0].toLowerCase() + key.substring(1);
}

/// Maps 400/422 validation errors (`errors: { FieldName: ['error'] }`) to form fields.
/// Keys are converted from PascalCase to camelCase, messages joined with `'; '`.
/// If no per-field errors exist and [fallbackField] is given, the [serverMessage]
/// is placed under [fallbackField].
Map<String, String> mapFieldErrors(
  ApiException exception, {
  String? fallbackField,
}) {
  final result = <String, String>{};
  final errors = exception.errors;
  if (errors != null && errors.isNotEmpty) {
    for (final entry in errors.entries) {
      final camelKey = _pascalToCamelCase(entry.key);
      result[camelKey] = entry.value.join('; ');
    }
  } else if (fallbackField != null) {
    final message = exception.serverMessage;
    if (message != null && message.isNotEmpty) {
      result[fallbackField] = message;
    }
  }
  return result;
}

/// Runs a request and converts transport errors to [ApiException].
Future<T> guardApi<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw ApiException.fromDio(error);
  }
}
