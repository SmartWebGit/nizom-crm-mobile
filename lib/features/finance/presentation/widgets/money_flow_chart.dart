import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_columns_chart.dart';

/// Income and expense over time (web `FinanceChart`): what came in stands on the line, what went
/// out hangs under it, and the heading holds the difference. An Admin's expense is without
/// salaries: it is named so, and no difference is counted from it.
class MoneyFlowChart extends StatelessWidget {
  const MoneyFlowChart({
    super.key,
    required this.entries,
    required this.withSalary,
  });

  /// The values of a column are its income and its expense.
  final List<ColumnsEntry> entries;
  final bool withSalary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppColumnsChart(
      mirrored: true,
      totalTitle: withSalary ? l10n.monthNet : l10n.moneyFlowPeriod,
      series: [
        (label: l10n.financeIncomeTitle, tone: AppTone.success),
        (
          label: withSalary
              ? l10n.financeExpensesTitle
              : l10n.moneyFlowExpenseNoSalary,
          tone: AppTone.error,
        ),
      ],
      entries: entries,
      total: (values) =>
          withSalary ? formatSignedTjs(values.first - values.last) : null,
      formatValue: formatTjs,
      formatMark: formatCompactAmount,
    );
  }
}
