import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/salary_row_filter.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The words of the salary screens, in one place. A new reason or status is added here.
extension PayrollIssueLabel on PayrollIssue {
  String label(AppLocalizations l10n) => switch (code) {
    PayrollCloseIssue.notCalculated => l10n.salaryIssueNotCalculated,
    PayrollCloseIssue.negativeNet => l10n.salaryIssueNegativeNet,
    PayrollCloseIssue.stale => l10n.salaryIssueStale,
    PayrollCloseIssue.correctionWarnings => l10n.salaryIssueCorrections(
      count ?? 0,
    ),
    PayrollCloseIssue.unconfirmedLessons => l10n.salaryIssueLessons(count ?? 0),
    PayrollCloseIssue.zeroNet => l10n.salaryIssueZeroNet,
  };
}

extension PayrollCloseLevelTone on PayrollCloseLevel {
  StatusTone get tone => switch (this) {
    PayrollCloseLevel.ready => StatusTone.success,
    PayrollCloseLevel.attention => StatusTone.warning,
    PayrollCloseLevel.blocked => StatusTone.error,
  };

  String label(AppLocalizations l10n) => switch (this) {
    PayrollCloseLevel.ready => l10n.salaryLevelReady,
    PayrollCloseLevel.attention => l10n.salaryLevelAttention,
    PayrollCloseLevel.blocked => l10n.salaryLevelBlocked,
  };
}

extension SalaryRowStatusLabel on SalaryRowStatus {
  String label(AppLocalizations l10n) => switch (this) {
    SalaryRowStatus.notCalculated => l10n.salaryStatusNotCalculated,
    SalaryRowStatus.calculated => l10n.salaryStatusCalculated,
    SalaryRowStatus.approved => l10n.salaryStatusApproved,
    SalaryRowStatus.paid => l10n.salaryStatusPaid,
  };
}

/// The status of a row; no record yet reads "Not calculated".
String salaryStatusLabel(AppLocalizations l10n, PayrollStatus? status) =>
    status == null ? l10n.salaryStatusNotCalculated : status.label(l10n);

extension PayrollAdjustmentTypeLabel on PayrollAdjustmentType {
  String label(AppLocalizations l10n) => switch (this) {
    PayrollAdjustmentType.bonus => l10n.salaryAdjBonus,
    PayrollAdjustmentType.fine => l10n.salaryAdjFine,
    PayrollAdjustmentType.advance => l10n.salaryAdjAdvance,
    PayrollAdjustmentType.debtCarriedOut => l10n.salaryAdjDebtOut,
    PayrollAdjustmentType.debtCarriedIn => l10n.salaryAdjDebtIn,
    PayrollAdjustmentType.lineCorrection => l10n.salaryAdjLineCorrection,
    PayrollAdjustmentType.manualLine => l10n.salaryAdjManualLine,
    PayrollAdjustmentType.rounding => l10n.salaryAdjRounding,
  };
}

/// What happened to a record (`PayrollEventKind`); `null` for a kind this app does not know.
String? salaryEventLabel(AppLocalizations l10n, int kind) => switch (kind) {
  0 => l10n.salaryEventCalculated,
  1 => l10n.salaryEventApproved,
  2 => l10n.salaryEventUnapproved,
  3 => l10n.salaryEventPaid,
  4 => l10n.salaryEventAdjustmentAdded,
  5 => l10n.salaryEventAdjustmentChanged,
  6 => l10n.salaryEventAdjustmentDeleted,
  7 => l10n.salaryEventDebtCarried,
  _ => null,
};
