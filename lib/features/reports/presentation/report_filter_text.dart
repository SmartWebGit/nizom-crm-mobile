import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_catalog.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// What a filter is set to, in words: "Yes", "01.12.2026 — 15.12.2026", "Cash, Card". [options] are
/// the values of a list filter with their names, `null` while they load; without a name for the
/// value the text is `null`, and only the filter's own name can be shown.
String? reportFilterText(
  AppLocalizations l10n,
  ReportFilterSpec filter,
  Object? value, {
  List<ReportOption>? options,
}) => switch (filter.type) {
  ReportFilterType.boolean => value == true ? l10n.reportsYes : l10n.reportsNo,
  ReportFilterType.text => value is String ? value.trim() : null,
  ReportFilterType.dateRange => _range(
    value,
    'from',
    'to',
    (bound) => parseDay(bound) == null ? null : formatDate(bound),
  ),
  ReportFilterType.numberRange => _range(
    value,
    'min',
    'max',
    (bound) => looseNum(bound)?.toString(),
  ),
  ReportFilterType.select ||
  ReportFilterType.multiselect => _titles(value, options),
  ReportFilterType.unknown => null,
};

/// "a — b"; an open end is "…".
String? _range(
  Object? value,
  String startKey,
  String endKey,
  String? Function(Object? bound) text,
) {
  final range = jsonObject(value);
  final start = text(range?[startKey]);
  final end = text(range?[endKey]);
  if (start == null && end == null) return null;
  return '${start ?? '…'} — ${end ?? '…'}';
}

String? _titles(Object? value, List<ReportOption>? options) {
  final picked = value is List ? value : [value];
  final titles = [
    for (final option in options ?? const <ReportOption>[])
      if (picked.contains(option.value)) option.title,
  ];
  return titles.isEmpty ? null : titles.join(', ');
}
