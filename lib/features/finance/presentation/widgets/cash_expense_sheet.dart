import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';

/// One expense paid out of the cash desk: what for, how much, who made it, and its history.
class CashExpenseSheet extends StatelessWidget {
  const CashExpenseSheet({super.key, required this.expense});

  final CashExpense expense;

  static Future<void> show(BuildContext context, CashExpense expense) =>
      showSheetWithHistory(
        context,
        record: (entityType: 'Transaction', entityId: expense.transactionId),
        title: _title(context, expense),
        builder: (_) => CashExpenseSheet(expense: expense),
      );

  static String _title(BuildContext context, CashExpense expense) =>
      expense.description ??
      expense.category?.label(context.l10n) ??
      context.l10n.walletOperationOther;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = expense.createdByName;
    return MoneyDetailsSheet(
      title: _title(context, expense),
      subtitle: formatDate(expense.transactionDate),
      amount: -expense.amount,
      facts: [
        if (expense.description != null) ?expense.category?.label(l10n),
        if (who != null) l10n.walletCashier(who),
        if (!expense.receiptPrinted) l10n.cashNoReceipt,
      ],
      hasHistory: true,
    );
  }
}
