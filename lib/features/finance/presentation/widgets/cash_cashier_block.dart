import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cashier_lines.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// One cashier's totals in the summary; a named cashier with top-ups without a receipt gets a
/// button that opens exactly those operations ([onOpenWithoutReceipt]).
class CashCashierBlock extends StatelessWidget {
  const CashCashierBlock({
    super.key,
    required this.cashier,
    required this.onOpenWithoutReceipt,
  });

  final CashierTotals cashier;
  final ValueChanged<int> onOpenWithoutReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userId = cashier.userId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceBlock(
          title: userId == null
              ? l10n.cashAutomatic
              : (cashier.name ?? l10n.walletOperationOther),
          children: [CashierLines(totals: cashier)],
        ),
        if (userId != null && cashier.withoutReceiptCount > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: '${l10n.cashNoReceipt} · ${cashier.withoutReceiptCount}',
            variant: AppButtonVariant.outline,
            size: AppButtonSize.small,
            onPressed: () => onOpenWithoutReceipt(userId),
          ),
        ],
      ],
    );
  }
}
