import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/monthly_trend.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/trend_metric.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';

/// The months of "How we grow" for one [metric], the newest first: the figures written out, with a
/// bar each to compare the months. The current month is marked "so far".
class MonthlyTrendsView extends StatelessWidget {
  const MonthlyTrendsView({
    super.key,
    required this.months,
    required this.metric,
    required this.withSalary,
  });

  final List<MonthlyTrend> months;
  final TrendMetric metric;

  /// The expenses hold salaries (SuperAdmin, Manager); an Admin's do not, and the legend says so.
  final bool withSalary;

  String _label(AppLocalizations l10n, MonthlyTrend month) {
    final name = formatMonthYear(l10n, month.month.month, month.month.year);
    return month.isCurrent ? l10n.dashboardMonthSoFar(name) : name;
  }

  static String _percent(num? value) =>
      value == null ? '—' : '${formatScore(value)} %';

  ProportionLine _line(AppLocalizations l10n, MonthlyTrend month, num max) {
    final label = _label(l10n, month);
    return switch (metric) {
      TrendMetric.money => ProportionLine(
        label: label,
        value: '${formatTjs(month.income)} / ${formatTjs(month.expense)}',
        bars: [
          (
            fraction: ProportionBars.share(month.income, max),
            tone: AppTone.success,
          ),
          (
            fraction: ProportionBars.share(month.expense, max),
            tone: AppTone.error,
          ),
        ],
      ),
      TrendMetric.collection => ProportionLine(
        label: label,
        value: _percent(month.collectionRate),
        bars: [
          (
            fraction: ProportionBars.share(month.collectionRate ?? 0, 100),
            tone: AppTone.success,
          ),
        ],
      ),
      TrendMetric.students => ProportionLine(
        label: label,
        value: l10n.dashboardStudentsMove(
          month.activeStudents,
          month.joinedStudents,
          month.leftStudents,
        ),
        bars: [
          (
            fraction: ProportionBars.share(month.activeStudents, max),
            tone: AppTone.info,
          ),
        ],
      ),
      TrendMetric.attendance => ProportionLine(
        label: label,
        value: _percent(month.attendancePercent),
        bars: [
          (
            fraction: ProportionBars.share(month.attendancePercent ?? 0, 100),
            tone: AppTone.info,
          ),
        ],
      ),
    };
  }

  num _max() {
    num max = 0;
    for (final month in months) {
      final values = switch (metric) {
        TrendMetric.money => [month.income, month.expense],
        TrendMetric.students => [month.activeStudents],
        _ => const <num>[],
      };
      for (final value in values) {
        if (value.abs() > max) max = value.abs();
      }
    }
    return max;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final max = _max();
    final legend = switch (metric) {
      TrendMetric.money => [
        l10n.dashboardIncomeExpenseLegend,
        if (!withSalary) l10n.dashboardExpenseNoSalary,
      ].join('. '),
      TrendMetric.collection => l10n.dashboardCollectionLegend,
      TrendMetric.students => l10n.dashboardStudentsLegend,
      TrendMetric.attendance => l10n.dashboardAttendanceLegend,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProportionBars(
          lines: [for (final month in months.reversed) _line(l10n, month, max)],
        ),
        const SizedBox(height: AppSpacing.s1),
        Text(
          legend,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
