import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';

/// A longer period is drawn by month: a column per day would be thinner than a hair on a phone.
const _maxDays = 62;

bool smsColumnsByMonth(List<SmsDayCounters> days) => days.length > _maxDays;

/// The parts of a column, from the bottom: what went, what waits, what did not go and why.
List<ColumnsSeries> smsColumnSeries(AppLocalizations l10n) => [
  (label: l10n.smsStatusSent, tone: AppTone.success),
  (label: l10n.smsStatusQueued, tone: AppTone.info),
  (label: l10n.smsStatusSkipped, tone: AppTone.neutral),
  (label: l10n.smsStatusBlocked, tone: AppTone.warning),
  (label: l10n.smsSummaryFailed, tone: AppTone.error),
];

List<num> _values(SmsCounters counters) => [
  counters.sent,
  counters.queued,
  counters.skipped,
  counters.blocked,
  counters.failed,
];

/// The columns of the SMS chart: a day each, or a month each for a long period.
List<ColumnsEntry> smsColumns(
  AppLocalizations l10n,
  List<SmsDayCounters> days,
) {
  if (!smsColumnsByMonth(days)) {
    return [
      for (final (:day, :counters) in days)
        (
          mark: formatDayMonthShort(l10n, day),
          title: formatDate(day),
          values: _values(counters),
        ),
    ];
  }
  final months = <(int, int), SmsCounters>{};
  for (final (:day, :counters) in days) {
    final key = (day.year, day.month);
    months[key] = (months[key] ?? const SmsCounters()) + counters;
  }
  return [
    for (final MapEntry(key: (year, month), value: counters) in months.entries)
      (
        mark: formatMonthTab(l10n, month),
        title: formatMonthYear(l10n, month, year),
        values: _values(counters),
      ),
  ];
}
