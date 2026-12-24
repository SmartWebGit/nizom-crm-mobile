import 'package:nizom_crm_mobile/features/reports/domain/analytics_group.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

extension AnalyticsGroupText on AnalyticsGroup {
  String label(AppLocalizations l10n) => switch (this) {
    AnalyticsGroup.money => l10n.reportsGroupMoney,
    AnalyticsGroup.payments => l10n.reportsGroupPayments,
    AnalyticsGroup.students => l10n.reportsGroupStudents,
    AnalyticsGroup.leads => l10n.reportsGroupLeads,
    AnalyticsGroup.other => l10n.reportsGroupOther,
  };
}
