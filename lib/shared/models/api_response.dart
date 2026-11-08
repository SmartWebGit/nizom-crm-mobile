/// `{ statusCode, data, message }`: the wrapper used by auth and by most single-entity endpoints.
/// The shape is not the same everywhere (see CLAUDE.md), so check `api/*.md` before using it.
class ApiResponse<T> {
  const ApiResponse({
    required this.statusCode,
    required this.data,
    this.message,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? data) fromData,
  ) {
    return ApiResponse(
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      data: fromData(json['data']),
      message: json['message'] as String?,
    );
  }

  final int statusCode;
  final T data;
  final String? message;
}
