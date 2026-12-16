import 'dart:convert';

import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';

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

/// What a report is asked for: its period, filters and grouping — the body of
/// `POST /api/Reports/{key}/run` and `/export` without the branch and the page
/// (`nizom-docs/api/reports.md`). An empty field is "not set": the server then takes its default
/// (the current month for every kind of period).
class ReportQuery {
  const ReportQuery({
    this.from,
    this.to,
    this.month,
    this.fromMonth,
    this.toMonth,
    this.filters = const {},
    this.groupBy,
    this.sort,
  });

  /// A [ReportPeriodType.range] period, both days included.
  final DateTime? from;
  final DateTime? to;

  /// A [ReportPeriodType.month] period (its first day).
  final DateTime? month;

  /// A [ReportPeriodType.months] period (first days).
  final DateTime? fromMonth;
  final DateTime? toMonth;

  /// Filter key -> JSON value: a value, a list, a bool, `{from, to}`, `{min, max}` or a string.
  final Map<String, Object?> filters;

  /// A grouping key; `null` is the detailed list.
  final String? groupBy;

  /// `{ key, direction }` as a link sent it; the screen itself keeps the report's default.
  final Map<String, Object?>? sort;

  bool get hasPeriod =>
      from != null ||
      to != null ||
      month != null ||
      fromMonth != null ||
      toMonth != null;

  /// How many filters are set (the count on the "Filters" button).
  int get activeFilters => filters.values.where(isFilterSet).length;

  ReportQuery withPeriod({
    DateTime? from,
    DateTime? to,
    DateTime? month,
    DateTime? fromMonth,
    DateTime? toMonth,
  }) => ReportQuery(
    from: from,
    to: to,
    month: month,
    fromMonth: fromMonth,
    toMonth: toMonth,
    filters: filters,
    groupBy: groupBy,
    sort: sort,
  );

  ReportQuery withFilters(Map<String, Object?> value) => ReportQuery(
    from: from,
    to: to,
    month: month,
    fromMonth: fromMonth,
    toMonth: toMonth,
    filters: {
      for (final entry in value.entries)
        if (isFilterSet(entry.value)) entry.key: entry.value,
    },
    groupBy: groupBy,
    sort: sort,
  );

  /// A grouping changes the columns, so a sort by a detailed column would be refused (400): it goes.
  ReportQuery withGroupBy(String? value) => ReportQuery(
    from: from,
    to: to,
    month: month,
    fromMonth: fromMonth,
    toMonth: toMonth,
    filters: filters,
    groupBy: value,
  );

  Map<String, Object?>? get _period => hasPeriod
      ? {
          if (from != null) 'from': formatApiDate(from!),
          if (to != null) 'to': formatApiDate(to!),
          if (month != null) 'month': formatApiMonth(month!),
          if (fromMonth != null) 'fromMonth': formatApiMonth(fromMonth!),
          if (toMonth != null) 'toMonth': formatApiMonth(toMonth!),
        }
      : null;

  /// The request body. [centerId] only for a SuperAdmin; the paging is ignored by `/export`.
  Map<String, Object?> toRequest({
    int? centerId,
    int pageNumber = 1,
    int pageSize = 50,
  }) => {
    'centerId': centerId,
    'period': _period,
    'filters': filters,
    'columns': const <String>[],
    'groupBy': groupBy,
    'sort': sort,
    'pageNumber': pageNumber,
    'pageSize': pageSize,
  };

  /// A ready request of a link (analytics, "needs attention"): its period, filters, grouping and
  /// sort; the branch and the paging are the screen's.
  factory ReportQuery.fromRequest(Map<String, dynamic>? json) {
    final period = jsonObject(json?['period']);
    final sort = jsonObject(json?['sort']);
    return ReportQuery(
      from: parseDate(period?['from']),
      to: parseDate(period?['to']),
      month: parseApiMonth(period?['month']),
      fromMonth: parseApiMonth(period?['fromMonth']),
      toMonth: parseApiMonth(period?['toMonth']),
      filters: {
        for (final entry in (jsonObject(json?['filters']) ?? const {}).entries)
          if (isFilterSet(entry.value)) entry.key: entry.value,
      },
      groupBy: nonEmptyString(json?['groupBy']),
      sort: sort == null || nonEmptyString(sort['key']) == null ? null : sort,
    );
  }

  String get _identity => jsonEncode({
    'period': _period,
    'filters': filters,
    'groupBy': groupBy,
    'sort': sort,
  });

  @override
  bool operator ==(Object other) =>
      other is ReportQuery && other._identity == _identity;

  @override
  int get hashCode => _identity.hashCode;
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
class ReportLink {
  const ReportLink(this.reportKey, [this.query = const ReportQuery()]);

  final String reportKey;
  final ReportQuery query;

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

  @override
  bool operator ==(Object other) =>
      other is ReportLink &&
      other.reportKey == reportKey &&
      other.query == query;

  @override
  int get hashCode => Object.hash(reportKey, query);
}
