import 'package:nizom_crm_mobile/core/enums/payroll_component_kind.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// Names of what a contract pays for, in one place for the contract screens.
extension PayrollComponentKindLabel on PayrollComponentKind {
  String label(AppLocalizations l10n) => switch (this) {
    PayrollComponentKind.fixed => l10n.payrollKindFixed,
    PayrollComponentKind.daily => l10n.payrollKindDaily,
    PayrollComponentKind.hourly => l10n.payrollKindHourly,
    PayrollComponentKind.perLesson => l10n.payrollKindPerLesson,
    PayrollComponentKind.perGroup => l10n.payrollKindPerGroup,
    PayrollComponentKind.percentage => l10n.payrollKindPercentage,
  };

  /// What the rate is counted in, under the field: money per month, per day..., or a share.
  String unit(AppLocalizations l10n) => switch (this) {
    PayrollComponentKind.fixed => l10n.payrollUnitMonth,
    PayrollComponentKind.daily => l10n.payrollUnitDay,
    PayrollComponentKind.hourly => l10n.payrollUnitHour,
    PayrollComponentKind.perLesson => l10n.payrollUnitLesson,
    PayrollComponentKind.perGroup => l10n.payrollUnitGroupMonth,
    PayrollComponentKind.percentage => l10n.payrollUnitPercent,
  };
}
