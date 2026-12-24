import 'package:nizom_crm_mobile/features/reports/domain/report_run.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

extension ReportValueTypeSort on ReportValueType {
  /// Goes by letters, not by size: names, phones, states.
  bool get isText => switch (this) {
    ReportValueType.text ||
    ReportValueType.status ||
    ReportValueType.boolean => true,
    _ => false,
  };

  bool get isDate =>
      this == ReportValueType.date || this == ReportValueType.dateTime;
}

/// Which way a column goes, in words that fit it: "newest first" for days, "A - Z" for names.
String sortDirectionText(
  AppLocalizations l10n,
  ReportValueType type,
  bool descending,
) {
  if (type.isDate) {
    return descending ? l10n.reportsSortDateDown : l10n.reportsSortDateUp;
  }
  if (type.isText) {
    return descending ? l10n.reportsSortTextDown : l10n.reportsSortTextUp;
  }
  return descending ? l10n.reportsSortNumberDown : l10n.reportsSortNumberUp;
}
