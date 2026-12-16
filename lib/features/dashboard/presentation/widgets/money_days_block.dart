import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/money_day.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';

/// "Money by day": the period's income, expense and (for those who see salaries) the difference,
/// then each day money moved, the newest first, income and expense with a bar each.
class MoneyDaysBlock extends StatelessWidget {
  const MoneyDaysBlock({
    super.key,
    required this.money,
    required this.withSalary,
  });

  final MoneyDays money;

  /// The expense holds salaries (SuperAdmin, Manager); an Admin's does not, so no difference.
  final bool withSalary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final days = [
      for (final day in money.days.reversed)
        if (!day.isEmpty) day,
    ];
    if (days.isEmpty) {
      return BlockEmptyCard(
        icon: LucideIcons.wallet,
        message: l10n.dashboardNoMoneyInPeriod,
      );
    }
    num max = 0;
    for (final day in days) {
      if (day.income.abs() > max) max = day.income.abs();
      if (day.expense.abs() > max) max = day.expense.abs();
    }
    final net = money.income - money.expense;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinanceLine(
                label: l10n.financeIncomeTitle,
                value: formatTjs(money.income),
                color: colors.successText,
              ),
              FinanceLine(
                label: withSalary
                    ? l10n.financeExpensesTitle
                    : l10n.dashboardExpenseNoSalary,
                value: formatTjs(money.expense),
              ),
              if (withSalary)
                FinanceLine(
                  label: l10n.monthNet,
                  value: formatTjs(net),
                  strong: true,
                  color: net < 0 ? colors.errorText : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        ProportionBars(
          lines: [
            for (final day in days)
              ProportionLine(
                label: formatDayGroup(l10n, day.date),
                value: '${formatTjs(day.income)} / ${formatTjs(day.expense)}',
                bars: [
                  (
                    fraction: ProportionBars.share(day.income, max),
                    tone: AppTone.success,
                  ),
                  (
                    fraction: ProportionBars.share(day.expense, max),
                    tone: AppTone.error,
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          l10n.dashboardIncomeExpenseLegend,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
