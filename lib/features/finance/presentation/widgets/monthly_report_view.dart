import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/monthly_report.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/monthly_checks_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/written_off_tile.dart';

/// The month's report, part by part: the till, its income and expenses by kind, tuition and
/// debts, wallets, salaries (not for an Admin), forgiven debts and the data checks.
class MonthlyReportView extends StatelessWidget {
  const MonthlyReportView({
    super.key,
    required this.report,
    required this.month,
  });

  final MonthlyReport report;

  /// The first day of the month the [report] is about.
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final summary = report.summary;
    final net = summary.netCashFlow;
    final payroll = report.payroll;
    final monthEnd = DateTime(month.year, month.month + 1, 0);
    final notice = report.notice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceBlock(
          title: l10n.monthCashTitle,
          children: [
            FinanceLine(
              label: l10n.financeIncomeTitle,
              value: formatTjs(summary.cashIncome),
              color: colors.successText,
            ),
            FinanceLine(
              label: l10n.financeExpensesTitle,
              value: formatTjs(summary.cashExpense),
            ),
            if (net != null)
              FinanceLine(
                label: l10n.monthNet,
                value: formatTjs(net),
                strong: true,
                color: net < 0 ? colors.errorText : null,
              ),
            if (notice != null)
              Text(
                notice,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        if (report.cashFlow.incomeItems.isNotEmpty)
          FinanceBlock(
            title: l10n.monthIncomeByKind,
            children: [
              for (final item in report.cashFlow.incomeItems)
                FinanceLine(
                  label: '${item.categoryLabel} · ${item.count}',
                  value: formatTjs(item.amount),
                ),
            ],
          ),
        if (report.cashFlow.expenseItems.isNotEmpty)
          FinanceBlock(
            title: l10n.monthExpensesByKind,
            children: [
              for (final item in report.cashFlow.expenseItems)
                FinanceLine(
                  label: '${item.categoryLabel} · ${item.count}',
                  value: formatTjs(item.amount),
                ),
            ],
          ),
        FinanceBlock(
          title: l10n.monthTuitionTitle,
          children: [
            FinanceLine(
              label: l10n.monthTuitionDue,
              value: formatTjs(summary.tuitionDue),
            ),
            FinanceLine(
              label: l10n.monthTuitionSettled,
              value: formatTjs(summary.tuitionSettled),
            ),
            FinanceLine(
              label: l10n.monthCollectionRate,
              value: '${formatScore(summary.collectionRate)}%',
              strong: true,
            ),
            FinanceLine(
              label: l10n.monthDebtCurrent,
              value: formatTjs(report.tuition.currentMonthDebt),
            ),
            FinanceLine(
              label: l10n.monthDebtOld,
              value: formatTjs(report.tuition.oldDebt),
            ),
            FinanceLine(
              label: l10n.monthDebtors,
              value: '${report.debtors.debtorsCount}',
            ),
          ],
        ),
        FinanceBlock(
          title: l10n.monthWalletsTitle,
          children: [
            FinanceLine(
              label: l10n.monthWalletOpening,
              value: formatTjs(report.wallet.openingWalletBalance),
            ),
            FinanceLine(
              label: l10n.walletOperationTopUp,
              value: formatTjs(report.wallet.topUps),
            ),
            FinanceLine(
              label: l10n.walletOperationMonthlyCharge,
              value: formatTjs(report.wallet.monthlyCharges),
            ),
            FinanceLine(
              label: l10n.walletOperationWithdraw,
              value: formatTjs(report.wallet.withdrawals),
            ),
            FinanceLine(
              label: l10n.monthWalletAdjustments,
              value: formatTjs(report.wallet.adjustments),
            ),
            FinanceLine(
              label: l10n.monthWalletClosing,
              value: formatTjs(report.wallet.closingWalletBalance),
              strong: true,
            ),
          ],
        ),
        if (payroll != null)
          FinanceBlock(
            title: l10n.monthPayrollTitle,
            children: [
              FinanceLine(
                label: l10n.monthPayrollAccrued,
                value: formatTjs(payroll.accruedTotal),
              ),
              FinanceLine(
                label: l10n.monthPayrollPaid,
                value: formatTjs(payroll.paidTotal),
              ),
              FinanceLine(
                label: l10n.monthPayrollPending,
                value: formatTjs(payroll.pendingTotal),
                strong: true,
              ),
            ],
          ),
        if (report.writtenOff.count > 0) ...[
          const SizedBox(height: AppSpacing.s4),
          WrittenOffTile(
            from: month,
            // This month up to today: the journal then calls it "This month".
            to: isAfterDushanbeToday(monthEnd)
                ? parseDate(dushanbeToday())!
                : monthEnd,
            amount: report.writtenOff.amount,
            count: report.writtenOff.count,
          ),
        ],
        MonthlyChecksBlock(reconciliation: report.reconciliation),
      ],
    );
  }
}
