import 'package:nizom_crm_mobile/core/enums/payment_method.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status.dart';
import 'package:nizom_crm_mobile/core/enums/payroll_status_label.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_adjustment.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_group.dart';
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
    PayrollCloseIssue.unconfirmedLessons => [
      l10n.salaryIssueLessons(count ?? 0),
      if (dates.isNotEmpty) salaryDays(l10n, dates),
    ].join(' · '),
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

extension SalaryPersonKindLabel on SalaryPersonKind {
  String label(AppLocalizations l10n) => switch (this) {
    SalaryPersonKind.mentor => l10n.mentorsTitle,
    SalaryPersonKind.employee => l10n.employeesTitle,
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

/// A teacher's group on a record: what it is besides its name, and how well its students pay.
extension PayrollGroupLabel on PayrollGroup {
  /// "Кластер · Английский · 09:00–10:30".
  String about(AppLocalizations l10n) =>
      [if (isCluster) l10n.clusterBadge, ?courseName, ?lessonTime].join(' · ');

  /// The web's steps: from 80 % the month is as good as paid, under 40 % it is a problem.
  StatusTone get collectionTone => switch (collectionPercentage) {
    >= 80 => StatusTone.success,
    >= 40 => StatusTone.warning,
    _ => StatusTone.error,
  };
}

/// Lesson days in one line: "4, 6, 11 нояб", at most [limit] of them, then "и ещё 3".
String salaryDays(
  AppLocalizations l10n,
  List<DateTime> dates, {
  int limit = 6,
}) {
  // Two lessons of one day are one day here.
  final days = {...dates}.toList()..sort();
  final shown = days.take(limit).toList();
  final text = [
    for (final (index, day) in shown.indexed)
      // The month is said once, after its last day.
      index + 1 < shown.length && shown[index + 1].month == day.month
          ? '${day.day}'
          : formatDayMonthShort(l10n, day),
  ].join(', ');
  final rest = days.length - shown.length;
  return rest > 0 ? '$text ${l10n.salaryDatesMore(rest)}' : text;
}

/// The first and the last day: "4 нояб — 18 нояб"; one day alone when they are the same or the other
/// one is not known.
String salaryDaySpan(AppLocalizations l10n, DateTime? first, DateTime? last) {
  final days = {
    for (final day in [first, last])
      if (day != null) formatDayMonthShort(l10n, day),
  };
  return switch ([...days]) {
    [final from, final to] => l10n.payrollPeriodRange(from, to),
    [final day] => day,
    _ => '',
  };
}

/// Under the sum of a payout: when it was paid and how, or when it was approved and that it waits.
String? salaryPayoutCaption(
  AppLocalizations l10n, {
  DateTime? approvedDate,
  DateTime? paidDate,
  PaymentMethod? method,
}) {
  if (paidDate != null) {
    return [
      l10n.salaryPaidOn(formatDate(paidDate)),
      ?method?.label(l10n),
    ].join(' · ');
  }
  if (approvedDate == null) return null;
  return [
    l10n.payslipApprovedOn(formatDate(approvedDate)),
    l10n.payslipAwaitingPayment,
  ].join(' · ');
}
