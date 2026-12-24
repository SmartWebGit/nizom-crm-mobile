import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';

part 'report_query.freezed.dart';

/// `YYYY-MM` of [month] (its day is ignored).
String formatApiMonth(DateTime month) =>
    '${month.year.toString().padLeft(4, '0')}-${month.month.toString().padLeft(2, '0')}';

/// `YYYY-MM` -> the first day of that month; `null` for anything else.
DateTime? parseApiMonth(Object? value) {
  if (value is! String) return null;
  final parts = value.trim().split('-');
  if (parts.length < 2) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) return null;
  return DateTime(year, month);
}

/// What a report is asked for: its period, filters, grouping, columns and order — the body of
/// `POST /api/Reports/{key}/run`, `/export` and `/pdf` without the branch and the page
/// (`nizom-docs/api/reports.md`). An empty field is "not set": the server then takes its default
/// (the current month for every kind of period, the catalog's default columns and order).
@Freezed(fromJson: false, toJson: false)
abstract class ReportQuery with _$ReportQuery {
  const ReportQuery._();

  const factory ReportQuery({
    /// A [ReportPeriodType.range] period, both days included.
    DateTime? from,
    DateTime? to,

    /// A [ReportPeriodType.month] period (its first day).
    DateTime? month,

    /// A [ReportPeriodType.months] period (first days).
    DateTime? fromMonth,
    DateTime? toMonth,

    /// Filter key -> JSON value: a value, a list, a bool, `{from, to}`, `{min, max}` or a string.
    @Default(<String, Object?>{}) Map<String, Object?> filters,

    /// A grouping key; `null` is the detailed list.
    String? groupBy,

    /// The picked columns in the catalog's order; `null` is the report's own set.
    List<String>? columns,

    /// `null` is the report's own order.
    ReportSort? sort,
  }) = _ReportQuery;

  bool get hasPeriod =>
      from != null ||
      to != null ||
      month != null ||
      fromMonth != null ||
      toMonth != null;

  /// How many filters are set (the count on the "Filters" key).
  int get activeFilters => filters.values.where(isFilterSet).length;

  ReportQuery withPeriod({
    DateTime? from,
    DateTime? to,
    DateTime? month,
    DateTime? fromMonth,
    DateTime? toMonth,
  }) => copyWith(
    from: from,
    to: to,
    month: month,
    fromMonth: fromMonth,
    toMonth: toMonth,
  );

  /// The period of [other], everything else as it is.
  ReportQuery withPeriodOf(ReportQuery other) => withPeriod(
    from: other.from,
    to: other.to,
    month: other.month,
    fromMonth: other.fromMonth,
    toMonth: other.toMonth,
  );

  ReportQuery withFilters(Map<String, Object?> value) => copyWith(
    filters: {
      for (final entry in value.entries)
        if (isFilterSet(entry.value)) entry.key: entry.value,
    },
  );

  /// A grouping has its own columns: the picked ones and an order by one of them would be refused
  /// (400), so they go.
  ReportQuery withGroupBy(String? value) =>
      copyWith(groupBy: value, columns: null, sort: null);

  Map<String, Object?>? get _period => hasPeriod
      ? {
          if (from != null) 'from': formatApiDate(from!),
          if (to != null) 'to': formatApiDate(to!),
          if (month != null) 'month': formatApiMonth(month!),
          if (fromMonth != null) 'fromMonth': formatApiMonth(fromMonth!),
          if (toMonth != null) 'toMonth': formatApiMonth(toMonth!),
        }
      : null;

  /// What a template keeps and `/run` takes alike: everything but the period.
  Map<String, Object?> toSettings() => {
    'filters': filters,
    'columns': columns ?? const <String>[],
    'groupBy': groupBy,
    'sort': sort?.toJson(),
  };

  /// The request body. [centerId] only for a SuperAdmin; the paging is ignored by `/export`.
  Map<String, Object?> toRequest({
    int? centerId,
    int pageNumber = 1,
    int pageSize = 50,
  }) => {
    'centerId': centerId,
    'period': _period,
    ...toSettings(),
    'pageNumber': pageNumber,
    'pageSize': pageSize,
  };

  /// A ready request of a link (analytics, "needs attention") or the settings of a template: its
  /// period, filters, columns, grouping and sort; the branch and the paging are the screen's.
  factory ReportQuery.fromRequest(Map<String, dynamic>? json) {
    final period = jsonObject(json?['period']);
    final columns = [
      for (final key in json?['columns'] as List? ?? const [])
        if (key is String) key,
    ];
    return ReportQuery(
      from: parseDate(period?['from']),
      to: parseDate(period?['to']),
      month: parseApiMonth(period?['month']),
      fromMonth: parseApiMonth(period?['fromMonth']),
      toMonth: parseApiMonth(period?['toMonth']),
      groupBy: nonEmptyString(json?['groupBy']),
      columns: columns.isEmpty ? null : columns,
      sort: ReportSort.fromJson(json?['sort']),
    ).withFilters(jsonObject(json?['filters']) ?? const {});
  }
}

/// An empty string, an empty list, `null` and a range with both ends empty do not filter
/// (`reports.md`: "фильтр не действует").
bool isFilterSet(Object? value) => switch (value) {
  null => false,
  String() => value.trim().isNotEmpty,
  List() => value.isNotEmpty,
  Map() => value.values.any((v) => v != null && v != ''),
  _ => true,
};

/// A report and the request it opens with: the key of a route, and what a link of the analytics
/// or of "Needs attention" asked for (empty when opened from the list).
@Freezed(fromJson: false, toJson: false)
abstract class ReportLink with _$ReportLink {
  const factory ReportLink(
    String reportKey, [
    @Default(ReportQuery()) ReportQuery query,
  ]) = _ReportLink;

  /// `link` of an analytics card or an attention item; `null` when it has none.
  static ReportLink? fromJson(Object? value) {
    final json = jsonObject(value);
    final key = nonEmptyString(json?['reportKey']);
    if (json == null || key == null) return null;
    return ReportLink(
      key,
      ReportQuery.fromRequest(jsonObject(json['request'])),
    );
  }
}
