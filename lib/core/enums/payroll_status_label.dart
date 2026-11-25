import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Status of a salary month (`my-payroll.md`): 0 Draft, 1 Calculated, 2 Approved, 3 Paid,
/// 4 Cancelled. Text and badge tone in one place for every salary screen.
extension PayrollStatusLabel on int {
  String payrollLabel(AppLocalizations l10n) => switch (this) {
    1 => l10n.salaryStatusCalculated,
    2 => l10n.salaryStatusApproved,
    3 => l10n.salaryStatusPaid,
    _ => l10n.salaryStatusDraft,
  };

  StatusTone get payrollTone => switch (this) {
    2 => StatusTone.info,
    3 => StatusTone.success,
    _ => StatusTone.neutral,
  };
}
