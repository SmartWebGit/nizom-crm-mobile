import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_column_spec.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_sort.dart';

/// How a report asks for its period (`period.type` of `GET /api/Reports/catalog`,
/// `nizom-docs/api/reports.md`).
enum ReportPeriodType {
  /// From a day to a day.
  range,

  /// One month.
  month,

  /// From a month to a month, at most 12.
  months,

  /// No period.
  none;

  static ReportPeriodType parse(Object? value) => switch (value) {
    'range' => range,
    'month' => month,
    'months' => months,
    _ => none,
  };
}

/// How a filter is entered (`filters[].type`). An unknown kind is not drawn.
enum ReportFilterType {
  select,
  multiselect,
  boolean,
  dateRange,
  numberRange,
  text,
  unknown;

  static ReportFilterType parse(Object? value) => switch (value) {
    'select' => select,
    'multiselect' => multiselect,
    'bool' => boolean,
    'dateRange' => dateRange,
    'numberRange' => numberRange,
    'text' => text,
    _ => unknown,
  };
}

/// A ready value of a list filter, or a value of `/options/{source}`: a key the server takes and
/// the text it shows in the request's language.
class ReportOption {
  const ReportOption({required this.value, required this.title});

  /// A string or a number, sent back as it came.
  final Object value;
  final String title;

  static ReportOption? fromJson(Map<String, dynamic> json) {
    final value = json['value'];
    if (value == null) return null;
    return ReportOption(
      value: value,
      title: nonEmptyString(json['title']) ?? '$value',
    );
  }
}

/// The period a report asks for.
class ReportPeriodSpec {
  const ReportPeriodSpec({
    required this.type,
    this.required = false,
    this.maxDays,
  });

  final ReportPeriodType type;
  final bool required;

  /// Only for [ReportPeriodType.range].
  final int? maxDays;

  factory ReportPeriodSpec.fromJson(Map<String, dynamic>? json) =>
      ReportPeriodSpec(
        type: ReportPeriodType.parse(json?['type']),
        required: json?['required'] == true,
        maxDays: looseInt(json?['maxDays']),
      );
}

/// One filter of a report.
class ReportFilterSpec {
  const ReportFilterSpec({
    required this.key,
    required this.title,
    required this.type,
    this.options = const [],
    this.source,
    this.dependsOn = const [],
  });

  final String key;
  final String title;
  final ReportFilterType type;

  /// The ready values; empty when they come from [source].
  final List<ReportOption> options;

  /// The key of `/options/{source}`, or `null`.
  final String? source;

  /// Keys of other filters whose values go with the `/options` request (groups of a course).
  final List<String> dependsOn;

  factory ReportFilterSpec.fromJson(Map<String, dynamic> json) =>
      ReportFilterSpec(
        key: trimmedString(json['key']),
        title: trimmedString(json['title']),
        type: ReportFilterType.parse(json['type']),
        options: [
          for (final item in json['options'] as List? ?? const [])
            if (item is Map<String, dynamic>) ?ReportOption.fromJson(item),
        ],
        source: nonEmptyString(json['source']),
        dependsOn: [
          for (final key in json['dependsOn'] as List? ?? const [])
            if (key is String) key,
        ],
      );
}

/// A way to sum the rows up (by day, by course...).
class ReportGrouping {
  const ReportGrouping({
    required this.key,
    required this.title,
    this.columns = const [],
  });

  final String key;
  final String title;

  /// The columns of the summed rows: other ones than the detailed list has.
  final List<ReportColumnSpec> columns;

  factory ReportGrouping.fromJson(Map<String, dynamic> json) => ReportGrouping(
    key: trimmedString(json['key']),
    title: trimmedString(json['title']),
    columns: ReportColumnSpec.listFromJson(json['columns']),
  );
}

/// One report of the catalog, as the server cut it for the role: what it has is allowed.
class ReportDef {
  const ReportDef({
    required this.key,
    required this.section,
    required this.sectionTitle,
    required this.title,
    required this.period,
    this.notice,
    this.filters = const [],
    this.columns = const [],
    this.groupings = const [],
    this.defaultSort,
  });

  final String key;
  final String section;
  final String sectionTitle;
  final String title;
  final String? notice;
  final ReportPeriodSpec period;
  final List<ReportFilterSpec> filters;

  /// The columns of the detailed list.
  final List<ReportColumnSpec> columns;
  final List<ReportGrouping> groupings;

  /// The order of the detailed list until the person picks one.
  final ReportSort? defaultSort;

  ReportFilterSpec? filter(String key) {
    for (final filter in filters) {
      if (filter.key == key) return filter;
    }
    return null;
  }

  /// The filter by a name or a phone: it stands above the rows as a search field.
  ReportFilterSpec? get search {
    final search = filter('search');
    return search?.type == ReportFilterType.text ? search : null;
  }

  /// What a "Reset" leaves of [filters]: the search, which has a cross of its own.
  Map<String, Object?> onlySearch(Map<String, Object?> filters) => {
    for (final entry in filters.entries)
      if (entry.key == search?.key) entry.key: entry.value,
  };

  /// [filters] with [key] set to [value] (`null` takes it off). The filters that depend on it (the
  /// group on the course) go too, so no stale value stays picked.
  Map<String, Object?> changeFilter(
    Map<String, Object?> filters,
    String key,
    Object? value,
  ) => {
    for (final entry in filters.entries)
      if (entry.key != key &&
          !(filter(entry.key)?.dependsOn.contains(key) ?? false))
        entry.key: entry.value,
    key: ?value,
  };

  /// The columns to pick from with this grouping ([groupBy] `null`: the detailed list).
  List<ReportColumnSpec> columnsFor(String? groupBy) {
    if (groupBy == null) return columns;
    for (final grouping in groupings) {
      if (grouping.key == groupBy) return grouping.columns;
    }
    return const [];
  }

  factory ReportDef.fromJson(Map<String, dynamic> json) => ReportDef(
    key: trimmedString(json['key']),
    section: trimmedString(json['section']),
    sectionTitle: trimmedString(json['sectionTitle']),
    title: trimmedString(json['title']),
    notice: nonEmptyString(json['notice']),
    period: ReportPeriodSpec.fromJson(jsonObject(json['period'])),
    filters:
        [
              for (final item in json['filters'] as List? ?? const [])
                if (item is Map<String, dynamic>)
                  ReportFilterSpec.fromJson(item),
            ]
            .where(
              (f) => f.key.isNotEmpty && f.type != ReportFilterType.unknown,
            )
            .toList(),
    columns: ReportColumnSpec.listFromJson(json['columns']),
    defaultSort: ReportSort.fromJson(json['defaultSort']),
    groupings: [
      for (final item in json['groupings'] as List? ?? const [])
        if (item is Map<String, dynamic>) ReportGrouping.fromJson(item),
    ].where((g) => g.key.isNotEmpty).toList(),
  );

  /// `data` of the catalog: its reports with a key, in the server's order.
  static List<ReportDef> listFromJson(Map<String, dynamic> data) => [
    for (final item in data['reports'] as List? ?? const [])
      if (item is Map<String, dynamic>) ReportDef.fromJson(item),
  ].where((r) => r.key.isNotEmpty).toList();
}
