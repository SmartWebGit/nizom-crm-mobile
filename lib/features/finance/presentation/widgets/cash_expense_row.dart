import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One expense paid out of the cash desk: what for, when, who made it and, when no paper receipt
/// was printed, a warning.
class CashExpenseRow extends StatelessWidget {
  const CashExpenseRow({super.key, required this.expense, this.onTap});

  final CashExpense expense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = expense.createdByName;
    final noReceipt = !expense.receiptPrinted;
    final tone = context.appColors.soft(
      noReceipt ? AppTone.warning : AppTone.neutral,
    );
    return AppTile(
      title:
          expense.description ??
          expense.category?.label(l10n) ??
          l10n.walletOperationOther,
      subtitle: [
        [
          if (expense.description != null) ?expense.category?.label(l10n),
          formatDate(expense.transactionDate),
        ].join(' · '),
        if (who != null) l10n.walletCashier(who),
        if (noReceipt) l10n.cashNoReceipt,
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 3,
      state: noReceipt ? TileState.attention : TileState.normal,
      leading: AppIconSquare(
        icon: LucideIcons.receipt,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: CashFlowAmount(amount: -expense.amount),
      onTap: onTap,
    );
  }
}
