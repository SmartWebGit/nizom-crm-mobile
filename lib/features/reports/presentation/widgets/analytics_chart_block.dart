import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/money_flow_chart.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/cash_flow_columns.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A money chart of the analytics (web `AnalyticsChartPanel`): income and expense over the period
/// as columns, or the money by category and by payment method as lines of figures with a bar, the
/// biggest first. Nothing is drawn when no money moved.
class AnalyticsChartBlock extends StatelessWidget {
  const AnalyticsChartBlock({
    super.key,
    required this.chart,
    required this.withSalary,
  });

  final AnalyticsChart chart;

  /// The expense holds salaries (SuperAdmin, Manager).
  final bool withSalary;

  @override
  Widget build(BuildContext context) {
    if (chart.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: chart.title),
        const SizedBox(height: AppSpacing.s2),
        if (chart.isCashFlow)
          MoneyFlowChart(
            withSalary: withSalary,
            entries: cashFlowColumns(context.l10n, chart.points),
          )
        else
          ProportionBars(lines: _lines()),
      ],
    );
  }

  /// One value per category or method: the first series.
  List<ProportionLine> _lines() {
    final key = chart.series.first.key;
    final tone = switch (chart.key) {
      'incomeByMethod' => AppTone.success,
      'expenseByCategory' => AppTone.error,
      _ => AppTone.info,
    };
    final rows = [
      for (final point in chart.points)
        if (point.values[key] case final value? when value != 0)
          (label: point.label, value: value),
    ]..sort((a, b) => b.value.compareTo(a.value));
    final max = rows.fold<num>(
      0,
      (max, row) => row.value.abs() > max ? row.value.abs() : max,
    );
    return [
      for (final row in rows)
        ProportionLine(
          label: row.label,
          value: formatTjs(row.value),
          bars: [(fraction: ProportionBars.share(row.value, max), tone: tone)],
        ),
    ];
  }
}
