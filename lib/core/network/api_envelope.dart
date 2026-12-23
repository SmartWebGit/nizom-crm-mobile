import 'package:dio/dio.dart';
import 'package:nizom_crm_mobile/core/network/api_exception.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

/// A JSON object from the API.
typedef JsonObject = Map<String, dynamic>;

/// Reads the `{ statusCode, data, message }` envelope the backend wraps its answers in (CLAUDE.md,
/// "Ответы API") the same way in every repository. What a missing `data` means is said at the
/// call: an error, a default, or nothing.
///
/// ```dart
/// final response = await _dio.get<JsonObject>('/Group/$id');
/// return response.dataObject(Group.fromJson);
/// ```
extension ApiEnvelope on Response<JsonObject> {
  /// `data` as one object. When it is missing or not an object: [orElse] if given, otherwise
  /// [missing] is thrown (by default an unknown error; a payslip passes a 404).
  T dataObject<T>(
    T Function(JsonObject json) fromJson, {
    T Function()? orElse,
    ApiException missing = const ApiException(kind: ApiErrorKind.unknown),
  }) {
    final value = data?['data'];
    if (value is JsonObject) return fromJson(value);
    if (orElse != null) return orElse();
    throw missing;
  }

  /// `data` as a list; entries that are not objects are skipped. A missing `data` is an empty list,
  /// or an unknown error when the list is [required] (`Group/my` always answers one).
  List<T> dataList<T>(
    T Function(JsonObject json) fromJson, {
    bool required = false,
  }) {
    final value = data?['data'];
    if (value is! List) {
      if (required) throw const ApiException(kind: ApiErrorKind.unknown);
      return const [];
    }
    return [
      for (final item in value)
        if (item is JsonObject) fromJson(item),
    ];
  }

  /// `data` as a list of texts (suggestions for a field); anything else in it is skipped.
  List<String> dataStrings() {
    final value = data?['data'];
    return value is List ? value.whereType<String>().toList() : const [];
  }

  /// One page whose rows lie inside `data` under [listKey] (`data: { summary, items: [...] }`),
  /// with `pageNumber, pageSize, totalPages, totalRecords` beside `data`, as in the dashboard's
  /// debtors. A missing list is an empty page.
  PaginatedResponse<T> pageIn<T>(
    String listKey,
    T Function(JsonObject json) fromJson,
  ) {
    final body = data;
    if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
    final inner = body['data'];
    return PaginatedResponse<T>.fromJson({
      ...body,
      'data': inner is JsonObject && inner[listKey] is List
          ? inner[listKey]
          : const <Object?>[],
    }, fromJson);
  }

  /// The whole body as one page of a list (`pageNumber, pageSize, totalPages, totalRecords, data`).
  PaginatedResponse<T> page<T>(T Function(JsonObject json) fromJson) {
    final body = data;
    if (body == null) throw const ApiException(kind: ApiErrorKind.unknown);
    return PaginatedResponse<T>.fromJson(body, fromJson);
  }
}
