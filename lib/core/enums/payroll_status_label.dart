import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Text and badge tone of a salary month, in one place for every salary screen.
extension PayrollStatusLabel on PayrollStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PayrollStatus.calculated => l10n.salaryStatusCalculated,
    PayrollStatus.approved => l10n.salaryStatusApproved,
    PayrollStatus.paid => l10n.salaryStatusPaid,
    // The mentor's cabinet never gets a cancelled month; should it come, it reads as a draft.
    PayrollStatus.draft || PayrollStatus.cancelled => l10n.salaryStatusDraft,
  };

  StatusTone get tone => switch (this) {
    PayrollStatus.approved => StatusTone.info,
    PayrollStatus.paid => StatusTone.success,
    PayrollStatus.draft ||
    PayrollStatus.calculated ||
    PayrollStatus.cancelled => StatusTone.neutral,
  };
}
