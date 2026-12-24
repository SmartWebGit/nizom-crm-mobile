import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/money_day.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_flow_chart.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_empty_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/time_columns.dart';

/// "Money by day" (web `FinanceChart`): the period's income, expense and (for those who see
/// salaries) the difference over its days, by month for a long period. A tap on a day shows its
/// figures.
class MoneyDaysBlock extends StatelessWidget {
  const MoneyDaysBlock({
    super.key,
    required this.days,
    required this.withSalary,
  });

  final List<MoneyDay> days;

  /// The expense holds salaries (SuperAdmin, Manager); an Admin's does not, so no difference.
  final bool withSalary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (days.every((day) => day.isEmpty)) {
      return BlockEmptyCard(
        icon: LucideIcons.wallet,
        message: l10n.dashboardNoMoneyInPeriod,
      );
    }
    return MoneyFlowChart(
      withSalary: withSalary,
      entries: timeColumns(l10n, [
        for (final day in days)
          (day: day.date, values: [day.income, day.expense]),
      ]),
    );
  }
}
