import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/money_change_card.dart';
import 'package:nizom_crm_mobile/features/finance/domain/finance_period.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_chart_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// Under "Money by day" (web `PeriodBreakdown` and the "▲ 25 %" of its strip): how the money moved
/// against the period before, where it went and how it came in. The server counts it for a period
/// of up to [ReportAnalytics.maxDays] days, for a longer one there is nothing to show.
class MoneyBreakdown extends ConsumerWidget {
  const MoneyBreakdown({
    super.key,
    required this.period,
    required this.withSalary,
  });

  final FinancePeriod period;

  /// The expense holds salaries (SuperAdmin, Manager).
  final bool withSalary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (period.days() > ReportAnalytics.maxDays) return const SizedBox.shrink();
    final analytics = periodAnalyticsProvider(period);

    return AsyncBlock<ReportAnalytics>(
      value: ref.watch(analytics),
      onRetry: () => ref.invalidate(analytics),
      loading: const SkeletonBox(height: 160),
      data: (analytics) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MoneyChangeCard(analytics: analytics, withSalary: withSalary),
          for (final key in const ['expenseByCategory', 'incomeByMethod'])
            if (analytics.chart(key) case final chart?)
              AnalyticsChartBlock(chart: chart, withSalary: withSalary),
        ],
      ),
    );
  }
}
