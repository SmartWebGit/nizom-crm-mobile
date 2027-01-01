import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';

/// The day's money in one direction: the total (cancellations off), how it was paid and what it
/// was, by the server's groups of lines.
class DailyCashBlock extends StatelessWidget {
  const DailyCashBlock({super.key, required this.type, required this.totals});

  final CashFlowType type;
  final CashFlowTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final theme = Theme.of(context);
    final income = type == CashFlowType.income;
    final notice = totals.notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FinanceLine(
          label: cashFlowTotalLabel(l10n, type, totals),
          value: formatTjs(totals.totalAmount),
          strong: true,
          color: totals.totalAmount == 0
              ? null
              : (income && totals.totalAmount > 0
                    ? colors.successText
                    : colors.errorText),
        ),
        FinanceLine(label: l10n.cashCount, value: '${totals.count}'),
        FinanceLine(
          label: l10n.paymentMethodCash,
          value: formatTjs(totals.cashAmount),
        ),
        FinanceLine(
          label: l10n.cashMethodOnline,
          value: formatTjs(totals.onlineAmount),
        ),
        if (totals.unknownMethodAmount != 0)
          FinanceLine(
            label: l10n.cashMethodUnknown,
            value: formatTjs(totals.unknownMethodAmount),
          ),
        if (totals.reversedAmount > 0)
          FinanceLine(
            label: l10n.cashReversedLabel(totals.reversalCount),
            value: formatTjs(totals.reversedAmount),
          ),
        if (totals.categoryBreakdown.isNotEmpty) const Divider(),
        for (final share in totals.categoryBreakdown)
          FinanceLine(
            label: '${share.categoryName} · ${share.count}',
            value: formatTjs(share.amount),
          ),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.s1h),
          Text(
            notice,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
