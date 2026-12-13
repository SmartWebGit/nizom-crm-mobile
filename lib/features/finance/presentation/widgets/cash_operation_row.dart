import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One top-up or refund for the manager: whose, when, how, by which cashier, and what is wrong
/// with it (no paper receipt, the client got no SMS) as the row's warning.
class CashOperationRow extends StatelessWidget {
  const CashOperationRow({super.key, required this.operation, this.onTap});

  final CashOperation operation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = WalletOperation.fromKey(operation.type);
    final cashier = operation.cashierName;
    final noReceipt = !operation.receiptPrinted && !operation.isReversed;
    final noSms = operation.clientNotified == false;
    final warn = noReceipt || noSms;
    final tone = context.appColors.soft(
      warn ? AppTone.warning : AppTone.neutral,
    );
    return AppTile(
      title:
          operation.studentName ??
          kind.label(l10n) ??
          l10n.walletOperationOther,
      subtitle: [
        [
          ?kind.label(l10n),
          formatDateTime(operation.createdAt),
          ?operation.paymentMethod?.label(l10n),
        ].join(' · '),
        if (cashier != null) l10n.walletCashier(cashier),
        [
          if (operation.isReversed) l10n.walletReversed,
          if (noReceipt) l10n.cashNoReceipt,
          if (noSms) l10n.cashNoSms,
        ].join(' · '),
      ].where((line) => line.isNotEmpty).join('\n'),
      subtitleMaxLines: 3,
      state: warn ? TileState.attention : TileState.normal,
      leading: AppIconSquare(
        icon: kind.icon,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: CashFlowAmount(
        amount: operation.amount,
        cancelled: operation.isReversed,
      ),
      onTap: onTap,
    );
  }
}
