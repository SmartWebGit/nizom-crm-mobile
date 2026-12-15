import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/proportion_bars.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// A money chart of the analytics as lines of figures: income and expense by day or month (only
/// the days money moved), or one series by category or payment method, the biggest first. Nothing
/// is drawn when no money moved.
class AnalyticsChartBlock extends StatelessWidget {
  const AnalyticsChartBlock({super.key, required this.chart});

  final AnalyticsChart chart;

  /// The colour of a series: income green, expense red, anything else blue.
  static AppTone _tone(String key, String chartKey) {
    if (key == 'income' || chartKey == 'incomeByMethod') return AppTone.success;
    if (key == 'expense' || chartKey == 'expenseByCategory') {
      return AppTone.error;
    }
    return AppTone.info;
  }

  @override
  Widget build(BuildContext context) {
    final series = chart.series;
    final points = [
      for (final point in chart.points)
        if (point.values.values.any((v) => v != 0)) point,
    ];
    if (series.isEmpty || points.isEmpty) return const SizedBox.shrink();
    // A one-series chart reads best sorted; a timeline keeps its order.
    if (series.length == 1) {
      final key = series.first.key;
      points.sort((a, b) => (b.values[key] ?? 0).compareTo(a.values[key] ?? 0));
    }
    num max = 0;
    for (final point in points) {
      for (final s in series) {
        final value = (point.values[s.key] ?? 0).abs();
        if (value > max) max = value;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: chart.title),
        const SizedBox(height: AppSpacing.s2),
        ProportionBars(
          lines: [
            for (final point in points)
              ProportionLine(
                label: point.label,
                value: [
                  for (final s in series) formatTjs(point.values[s.key] ?? 0),
                ].join(' / '),
                bars: [
                  for (final s in series)
                    (
                      fraction: ProportionBars.share(
                        point.values[s.key] ?? 0,
                        max,
                      ),
                      tone: _tone(s.key, chart.key),
                    ),
                ],
              ),
          ],
        ),
        if (series.length > 1) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            series.map((s) => s.title).join(' / '),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
