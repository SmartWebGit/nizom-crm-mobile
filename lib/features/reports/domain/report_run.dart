import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/shared/models/paginated_response.dart';

/// How a value of a report is written (`columns[].type`, `summary[].type`). An unknown type is
/// shown as text.
enum ReportValueType {
  text,
  integer,
  money,
  percent,
  number,
  date,
  dateTime,
  boolean,
  status;

  static ReportValueType parse(Object? value) => switch (value) {
    'integer' => integer,
    'money' => money,
    'percent' => percent,
    'number' => number,
    'date' => date,
    'dateTime' => dateTime,
    'bool' => boolean,
    'status' => status,
    _ => text,
  };
}

/// A column of the answer: what the rows really hold, in order.
class ReportColumn {
  const ReportColumn({
    required this.key,
    required this.title,
    required this.type,
  });

  final String key;
  final String title;
  final ReportValueType type;

  factory ReportColumn.fromJson(Map<String, dynamic> json) => ReportColumn(
    key: trimmedString(json['key']),
    title: trimmedString(json['title']),
    type: ReportValueType.parse(json['type']),
  );
}

/// One figure over every row of the filter (`summary`, the cards above the table), or one card of
/// the analytics.
class ReportFigure {
  const ReportFigure({
    required this.key,
    required this.title,
    required this.type,
    this.value,
  });

  final String key;
  final String title;
  final ReportValueType type;
  final Object? value;

  factory ReportFigure.fromJson(Map<String, dynamic> json) => ReportFigure(
    key: trimmedString(json['key']),
    title: trimmedString(json['title']),
    type: ReportValueType.parse(json['type'] ?? json['valueType']),
    value: json['value'],
  );
}

/// One row: column key -> value. Its link (`_ref`) is not followed on the phone yet.
class ReportRow {
  const ReportRow(this.values);

  final Map<String, Object?> values;

  factory ReportRow.fromJson(Map<String, dynamic> json) => ReportRow({
    for (final entry in json.entries)
      if (!entry.key.startsWith('_')) entry.key: entry.value,
  });
}

/// A page of a report (`POST /api/Reports/{key}/run`): its texts, columns and summary, the page's
/// rows and the totals over all pages.
class ReportRun {
  const ReportRun({
    required this.title,
    required this.columns,
    required this.summary,
    required this.totals,
    required this.page,
    this.periodTitle,
    this.notice,
  });

  final String title;
  final String? periodTitle;
  final String? notice;
  final List<ReportColumn> columns;
  final List<ReportFigure> summary;

  /// Column key -> the total of that column over all pages.
  final Map<String, Object?> totals;
  final PaginatedResponse<ReportRow> page;

  /// Reads `data` of the answer; [page] is the rows with the paging beside `data`.
  factory ReportRun.fromJson(
    Map<String, dynamic> data,
    PaginatedResponse<ReportRow> page,
  ) => ReportRun(
    title: trimmedString(data['title']),
    periodTitle: nonEmptyString(data['periodTitle']),
    notice: nonEmptyString(data['notice']),
    columns: [
      for (final item in data['columns'] as List? ?? const [])
        if (item is Map<String, dynamic>) ReportColumn.fromJson(item),
    ].where((c) => c.key.isNotEmpty).toList(),
    summary: [
      for (final item in data['summary'] as List? ?? const [])
        if (item is Map<String, dynamic>) ReportFigure.fromJson(item),
    ],
    totals: jsonObject(data['totals']) ?? const {},
    page: page,
  );
}
