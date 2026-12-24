import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/sms/domain/sms_counters.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/time_columns.dart';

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
) => timeColumns(l10n, [
  for (final (:day, :counters) in days) (day: day, values: _values(counters)),
]);
