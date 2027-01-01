import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';

/// What one cashier (or everyone) took and gave back in the period; a line with nothing in it is
/// left out, except what was taken.
class CashierLines extends StatelessWidget {
  const CashierLines({super.key, required this.totals, this.detailed = false});

  final CashierTotals totals;

  /// The totals of everyone: the top-ups split by method too.
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final t = totals;
    String counted(num amount, int count) => count > 0
        ? '${formatTjs(amount)} · ${l10n.cashCountShort(count)}'
        : formatTjs(amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceLine(
          label: l10n.cashTakenIn,
          value: counted(t.topUpTotal, t.topUpCount),
          strong: true,
          color: t.topUpTotal > 0 ? colors.successText : null,
        ),
        if (detailed) ...[
          FinanceLine(
            label: l10n.paymentMethodCash,
            value: formatTjs(t.topUpCash),
          ),
          FinanceLine(
            label: l10n.cashMethodOnline,
            value: formatTjs(t.topUpNonCash),
          ),
        ],
        if (t.topUpUnknownMethod > 0)
          FinanceLine(
            label: l10n.cashMethodUnknown,
            value: formatTjs(t.topUpUnknownMethod),
          ),
        if (t.withdrawCount > 0)
          FinanceLine(
            label: l10n.walletOperationWithdraw,
            value: counted(t.withdrawAmount, t.withdrawCount),
          ),
        if (t.reversalCount > 0)
          FinanceLine(
            label: l10n.walletOperationReversal,
            value: counted(t.reversalAmount, t.reversalCount),
            color: colors.errorText,
          ),
        if (t.withoutReceiptCount > 0)
          FinanceLine(
            label: l10n.cashNoReceipt,
            value: counted(t.withoutReceiptCashAmount, t.withoutReceiptCount),
          ),
        if (t.expenseCount > 0)
          FinanceLine(
            label: l10n.financeExpensesTitle,
            value: counted(t.expenseAmount, t.expenseCount),
          ),
      ],
    );
  }
}
