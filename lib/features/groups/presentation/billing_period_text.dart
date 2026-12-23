import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The days of a payment period, "1 Dec – 31 Dec"; `null` without one. [nextStart] is the day the
/// next period starts, as the server sends the end.
String? billingPeriodText(
  AppLocalizations l10n,
  DateTime? start,
  DateTime? nextStart,
) {
  if (start == null || nextStart == null) return null;
  final last = DateTime(nextStart.year, nextStart.month, nextStart.day - 1);
  return '${formatDayMonthShort(l10n, start)} – ${formatDayMonthShort(l10n, last)}';
}
