import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/core/utils/json_readers.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// A value of a report as text, by its [type] (`nizom-docs/api/reports.md`, "Значения"): money as
/// `1 234 TJS`, a percent with `%`, a date `DD.MM.YYYY`, a status by its text. No value is "—".
String formatReportValue(
  AppLocalizations l10n,
  ReportValueType type,
  Object? value,
) {
  if (value == null) return '—';
  final number = looseNum(value);
  return switch (type) {
    ReportValueType.money when number != null => formatTjs(number),
    ReportValueType.percent when number != null => formatPercent(number),
    ReportValueType.integer when number != null => formatAmount(number.round()),
    ReportValueType.number when number != null => formatAmount(number),
    ReportValueType.date => formatDate(value),
    ReportValueType.dateTime => formatDateTime(value),
    ReportValueType.boolean => value == true ? l10n.reportsYes : l10n.reportsNo,
    ReportValueType.status => reportStatus(value)?.text ?? '—',
    _ => value is String ? (nonEmptyString(value) ?? '—') : '$value',
  };
}

/// A status cell (`{ text, tone }`): its text and the badge tone; an unknown tone is neutral.
({String text, AppTone tone})? reportStatus(Object? value) {
  final json = jsonObject(value);
  final text = nonEmptyString(json?['text']) ?? nonEmptyString(value);
  if (text == null) return null;
  final tone = switch (json?['tone']) {
    'success' => AppTone.success,
    'warning' => AppTone.warning,
    'danger' => AppTone.error,
    'info' => AppTone.info,
    _ => AppTone.neutral,
  };
  return (text: text, tone: tone);
}
