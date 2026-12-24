import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';

/// A longer period is drawn by month: a column per day would be thinner than a hair on a phone.
const _maxDays = 62;

/// Whether a period of [days] is drawn by month.
bool isDrawnByMonth(int days) => days > _maxDays;

/// The columns of an `AppColumnsChart` over the [days] of a period: a day each, or a month each for
/// a long one ([isDrawnByMonth]).
List<ColumnsEntry> timeColumns(
  AppLocalizations l10n,
  List<({DateTime day, List<num> values})> days,
) {
  if (!isDrawnByMonth(days.length)) {
    return [
      for (final (:day, :values) in days)
        (
          mark: formatDayMonthShort(l10n, day),
          title: formatDate(day),
          values: values,
        ),
    ];
  }
  final months = <(int, int), List<num>>{};
  for (final (:day, :values) in days) {
    final sums = months[(day.year, day.month)];
    months[(day.year, day.month)] = sums == null
        ? values
        : [for (final (i, sum) in sums.indexed) sum + values[i]];
  }
  return [
    for (final MapEntry(key: (year, month), value: sums) in months.entries)
      (
        mark: formatMonthTab(l10n, month),
        title: formatMonthYear(l10n, month, year),
        values: sums,
      ),
  ];
}
