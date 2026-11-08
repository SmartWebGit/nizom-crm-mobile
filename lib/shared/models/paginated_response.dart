/// Envelope of every paginated list endpoint.
class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalRecords,
    required this.data,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) {
    final items = json['data'] as List<dynamic>? ?? const [];
    return PaginatedResponse(
      pageNumber: (json['pageNumber'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? items.length,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      totalRecords: (json['totalRecords'] as num?)?.toInt() ?? items.length,
      data: items
          .map((item) => fromItem(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalRecords;
  final List<T> data;

  bool get hasNextPage => pageNumber < totalPages;
}
