import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show IconData;
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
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

/// The icon of a line: a wallet operation's own, a coin for the rest.
IconData cashFlowKindIcon(CashFlowRow row) =>
    row.operation == WalletOperation.other
    ? LucideIcons.coins
    : row.operation.icon;
