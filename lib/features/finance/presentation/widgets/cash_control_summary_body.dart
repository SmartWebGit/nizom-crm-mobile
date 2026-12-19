import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_attention_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_cashier_block.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_tab_hint.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cashier_lines.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_block.dart';

/// The cash control's summary: everyone's totals, what needs a look (each counter opens its
/// tab), then each cashier.
class CashControlSummaryBody extends StatelessWidget {
  const CashControlSummaryBody({
    super.key,
    required this.summary,
    required this.onOpenTab,
    required this.onOpenWithoutReceipt,
  });

  final CashControlSummary summary;
  final ValueChanged<CashTab> onOpenTab;

  /// A cashier's button: their operations without a receipt.
  final ValueChanged<int> onOpenWithoutReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceBlock(
          title: l10n.cashTotalsEveryone,
          children: [CashierLines(totals: summary.totals, detailed: true)],
        ),
        CashAttentionBlock(
          summary: summary,
          onOpen: onOpenTab,
          onOpenComplaints: () => context.push(AppRoutes.complaints),
        ),
        if (summary.cashiers.any(
          (c) => c.userId != null && c.withoutReceiptCount > 0,
        )) ...[
          const SizedBox(height: AppSpacing.s2),
          CashTabHint(text: l10n.cashSummaryHint),
        ],
        for (final cashier in summary.cashiers)
          CashCashierBlock(
            cashier: cashier,
            onOpenWithoutReceipt: onOpenWithoutReceipt,
          ),
      ],
    );
  }
}
