import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_query.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';

/// The columns of the analytics' money chart, income and expense of each point. The server names a
/// point by its day (`01.11.2026`) or, for a period over 31 days, by its month (`11.2026`,
/// `nizom-docs/api/reports.md`); a name of another form stays as it came.
List<ColumnsEntry> cashFlowColumns(
  AppLocalizations l10n,
  List<AnalyticsPoint> points,
) => [
  for (final point in points)
    _entry(l10n, point.label, [
      point.values['income'] ?? 0,
      point.values['expense'] ?? 0,
    ]),
];

ColumnsEntry _entry(AppLocalizations l10n, String label, List<num> values) {
  if (label.split('.') case [final month, final year]) {
    final date = parseApiMonth('$year-$month');
    if (date != null) {
      return (
        mark: formatMonthTab(l10n, date.month),
        title: formatMonthYear(l10n, date.month, date.year),
        values: values,
      );
    }
  }
  final day = parseDate(label);
  return (
    mark: day == null ? label : formatDayMonthShort(l10n, day),
    title: label,
    values: values,
  );
}
