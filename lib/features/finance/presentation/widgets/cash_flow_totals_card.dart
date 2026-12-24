import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_figure.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_totals.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The period's sums over the income or expenses: the total (cancellations already off), how
/// many lines, and for income how it came in. "Method not given" only when there is such money.
class CashFlowTotalsCard extends StatelessWidget {
  const CashFlowTotalsCard({
    super.key,
    required this.type,
    required this.totals,
  });

  final CashFlowType type;
  final CashFlowTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final income = type == CashFlowType.income;
    final total = totals.totalAmount;
    final notice = totals.notice;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DeskFigure(
                  label: cashFlowTotalLabel(l10n, type, totals),
                  value: formatTjs(total),
                  hint: totals.reversedAmount > 0
                      ? l10n.cashReversedTotal(formatTjs(totals.reversedAmount))
                      : null,
                  color: total == 0
                      ? null
                      : (income && total > 0
                            ? colors.successText
                            : colors.errorText),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: DeskFigure(
                  label: l10n.cashCount,
                  value: '${totals.count}',
                ),
              ),
            ],
          ),
          if (income) ...[
            const SizedBox(height: AppSpacing.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DeskFigure(
                    label: l10n.paymentMethodCash,
                    value: formatTjs(totals.cashAmount),
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: DeskFigure(
                    label: l10n.cashMethodOnline,
                    value: formatTjs(totals.onlineAmount),
                  ),
                ),
              ],
            ),
          ],
          if (totals.unknownMethodAmount != 0) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              l10n.cashUnknownMethodTotal(
                formatTjs(totals.unknownMethodAmount),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.soft(AppTone.warning).foreground,
              ),
            ),
          ],
          if (notice != null) ...[
            const SizedBox(height: AppSpacing.s2),
            Text(
              notice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
