import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/audit/presentation/show_sheet_with_history.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/money_link.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_details_sheet.dart';

/// One top-up or refund the manager checks: how and by whom the money was taken, whether the
/// client got the paper receipt and the SMS, the student and the receipt itself.
class CashOperationSheet extends StatelessWidget {
  const CashOperationSheet({super.key, required this.operation});

  final CashOperation operation;

  static Future<void> show(BuildContext context, CashOperation operation) =>
      showSheetWithHistory(
        context,
        record: (entityType: 'AccountLog', entityId: operation.accountLogId),
        title: _title(context, operation),
        builder: (_) => CashOperationSheet(operation: operation),
      );

  static String _title(BuildContext context, CashOperation operation) {
    final l10n = context.l10n;
    return WalletOperation.fromKey(operation.type).label(l10n) ??
        l10n.walletOperationOther;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cashier = operation.cashierName;
    final studentId = operation.studentId;
    return MoneyDetailsSheet(
      title: _title(context, operation),
      subtitle: formatDateTime(operation.createdAt),
      amount: operation.amount,
      cancelled: operation.isReversed,
      facts: [
        operation.paymentMethod?.label(l10n) ?? l10n.cashMethodUnknown,
        if (cashier != null) l10n.walletCashier(cashier),
        ?operation.note,
        if (operation.isReversed)
          l10n.walletReversed
        else if (!operation.receiptPrinted)
          l10n.cashNoReceipt,
        if (operation.clientNotified == false) l10n.cashNoSms,
      ],
      links: [
        if (studentId != null)
          MoneyLink.person(
            l10n,
            CashRecipientType.student,
            id: studentId,
            name: operation.studentName,
          ),
      ],
      receiptCode: operation.receiptCode,
      hasHistory: true,
    );
  }
}
