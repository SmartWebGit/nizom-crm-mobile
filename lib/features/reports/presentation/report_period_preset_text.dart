import 'package:nizom_crm_mobile/features/reports/domain/report_period_preset.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

extension ReportPeriodPresetText on ReportPeriodPreset {
  String label(AppLocalizations l10n) => switch (this) {
    ReportPeriodPreset.today => l10n.periodToday,
    ReportPeriodPreset.yesterday => l10n.periodYesterday,
    ReportPeriodPreset.thisWeek => l10n.periodThisWeek,
    ReportPeriodPreset.thisMonth => l10n.periodThisMonth,
    ReportPeriodPreset.lastMonth => l10n.periodLastMonth,
  };
}
