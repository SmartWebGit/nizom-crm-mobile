import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The money screens' periods in words; a custom one reads as its days, `01.03.2026 — 15.03.2026`.
extension FinancePeriodLabel on FinancePeriod {
  String label(AppLocalizations l10n) {
    if (isCustom) {
      final days = range();
      return '${formatDate(days.from)} — ${formatDate(days.to)}';
    }
    if (this == FinancePeriod.today) return l10n.periodToday;
    if (this == FinancePeriod.yesterday) return l10n.periodYesterday;
    if (this == FinancePeriod.thisMonth) return l10n.periodThisMonth;
    return l10n.periodLastMonth;
  }
}

extension CashFlowMethodFilterLabel on CashFlowMethodFilter {
  String label(AppLocalizations l10n) => switch (this) {
    CashFlowMethodFilter.cash => l10n.paymentMethodCash,
    CashFlowMethodFilter.online => l10n.cashMethodOnline,
    CashFlowMethodFilter.unknown => l10n.cashMethodUnknown,
  };
}

extension CashMethodLabel on CashMethodFilter {
  String label(AppLocalizations l10n) => switch (this) {
    CashMethodFilter.cash => l10n.paymentMethodCash,
    CashMethodFilter.card => l10n.paymentMethodCard,
    CashMethodFilter.online => l10n.cashMethodOnline,
    CashMethodFilter.unknown => l10n.cashMethodUnknown,
  };
}

extension CashCorrectionKindLabel on CashCorrectionKind {
  String label(AppLocalizations l10n) => switch (this) {
    CashCorrectionKind.reversal => l10n.walletOperationReversal,
    CashCorrectionKind.withdraw => l10n.walletOperationWithdraw,
    CashCorrectionKind.adjustment => l10n.walletOperationAdjustment,
    CashCorrectionKind.discount => l10n.walletOperationDiscount,
  };
}

/// What a line of the income or expenses is, by its stable keys: the category of a manual line,
/// the kind of a wallet line, a salary. The server's own caption only for a kind not known here.
String cashFlowKindLabel(AppLocalizations l10n, CashFlowRow row) {
  final category = row.category;
  if (category != null) return category.label(l10n);
  return cashKindKeyLabel(l10n, row.typeKey, row.type);
}

/// The words of a kind of line by its `typeKey`; [serverLabel] only for a key not known here.
String cashKindKeyLabel(
  AppLocalizations l10n,
  String key,
  String? serverLabel,
) => switch (key) {
  'Salary' || 'PayrollPayout' => l10n.cashKindSalary,
  'SalaryAdvance' => l10n.txCategorySalaryAdvance,
  'ManualIncome' => l10n.cashKindManualIncome,
  'ManualExpense' || 'Expense' => l10n.cashKindManualExpense,
  _ =>
    WalletOperation.fromKey(key).label(l10n) ??
        serverLabel ??
        l10n.walletOperationOther,
};

/// The name of a total: expenses without the salaries (an Admin's) go by the server's own words
/// for them, "Expenses without salary".
String cashFlowTotalLabel(
  AppLocalizations l10n,
  CashFlowType type,
  CashFlowTotals totals,
) {
  final renamed = type == CashFlowType.expense && totals.salaryExcluded;
  return (renamed ? totals.expenseTitle : null) ?? l10n.cashTotal;
}

/// An operation another line points to: what it was and how much, `Пополнение · 500 TJS`.
String cashEntryTitle(AppLocalizations l10n, CashEntry entry) => [
  WalletOperation.fromKey(entry.type).label(l10n) ?? l10n.walletOperationOther,
  formatTjs(entry.amount.abs()),
].join(' · ');

/// When that operation was made and by which cashier.
String cashEntryMeta(AppLocalizations l10n, CashEntry entry) => [
  formatDateTime(entry.createdAt),
  if (entry.cashierName case final who?) l10n.walletCashier(who),
].join(' · ');

/// The icon of a line: a wallet operation's own, a coin for the rest.
IconData cashFlowKindIcon(CashFlowRow row) =>
    row.operation == WalletOperation.other
    ? LucideIcons.coins
    : row.operation.icon;

extension SmsProblemReasonLabel on SmsProblemReason {
  String label(AppLocalizations l10n) => switch (this) {
    SmsProblemReason.noPhone => l10n.cashSmsReasonNoPhone,
    SmsProblemReason.disabled => l10n.cashSmsReasonDisabled,
    SmsProblemReason.invalidPhone => l10n.cashSmsReasonInvalidPhone,
    SmsProblemReason.demoCenter => l10n.cashSmsReasonDemoCenter,
    SmsProblemReason.noBalance => l10n.cashSmsReasonNoBalance,
    SmsProblemReason.failed => l10n.cashSmsReasonFailed,
    SmsProblemReason.undelivered => l10n.cashSmsReasonUndelivered,
    SmsProblemReason.expired => l10n.cashSmsReasonExpired,
    SmsProblemReason.notSent => l10n.cashSmsReasonNotSent,
  };
}

extension SuspiciousPhoneReasonLabel on SuspiciousPhoneReason {
  String label(AppLocalizations l10n) => switch (this) {
    SuspiciousPhoneReason.employeePhone => l10n.cashPhoneReasonEmployee,
    SuspiciousPhoneReason.sharedStudentPhone => l10n.cashPhoneReasonShared,
    SuspiciousPhoneReason.recentlyChanged => l10n.cashPhoneReasonChanged,
  };

  /// Why it matters, one sentence under the title.
  String hint(AppLocalizations l10n) => switch (this) {
    SuspiciousPhoneReason.employeePhone => l10n.cashPhoneHintEmployee,
    SuspiciousPhoneReason.sharedStudentPhone => l10n.cashPhoneHintShared,
    SuspiciousPhoneReason.recentlyChanged => l10n.cashPhoneHintChanged,
  };
}

extension ChargeAnomalyKindLabel on ChargeAnomalyKind {
  String label(AppLocalizations l10n) => switch (this) {
    ChargeAnomalyKind.duplicateCharge => l10n.cashAnomalyDuplicate,
    ChargeAnomalyKind.amountMismatch => l10n.cashAnomalyMismatch,
    ChargeAnomalyKind.chargedAfterLeaving => l10n.cashAnomalyAfterLeaving,
    ChargeAnomalyKind.inconsistentCycle => l10n.cashAnomalyCycle,
  };
}
