import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_chart_block.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_figure_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Analytics" (web `/reports/analytics`): the period's main figures beside the period before —
/// money, tuition and debts, students, attendance, applications — and where the money came from and
/// went. A figure opens the report with the rows behind it.
/// The analytics take at most 92 days (`nizom-docs/api/reports.md`).
const _analyticsMaxDays = 92;

class ReportAnalyticsScreen extends ConsumerWidget {
  const ReportAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.reportsAnalyticsTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(reportAnalyticsProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FinancePeriodChip(
                maxDays: _analyticsMaxDays,
                value: ref.watch(analyticsPeriodProvider),
                onChanged: (period) {
                  if (period != null) {
                    ref.read(analyticsPeriodProvider.notifier).set(period);
                  }
                },
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<ReportAnalytics>(
              value: ref.watch(reportAnalyticsProvider),
              onRetry: () => ref.invalidate(reportAnalyticsProvider),
              loading: const SkeletonBox(height: 320),
              data: (analytics) {
                final notice = analytics.notice;
                final previousFrom = analytics.previousFrom;
                final previousTo = analytics.previousTo;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (previousFrom != null && previousTo != null) ...[
                      Text(
                        l10n.reportsComparedWith(
                          '${formatDate(previousFrom)} — ${formatDate(previousTo)}',
                        ),
                        style: muted,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                    ],
                    KpiGrid(
                      children: [
                        for (final card in analytics.cards)
                          AnalyticsFigureCard(
                            card: card,
                            onTap: switch (card.link) {
                              final link? => () => context.push(
                                AppRoutes.report(link.reportKey),
                                extra: link,
                              ),
                              null => null,
                            },
                          ),
                      ],
                    ),
                    for (final chart in analytics.charts)
                      AnalyticsChartBlock(chart: chart),
                    if (notice != null) ...[
                      const SizedBox(height: AppSpacing.s3),
                      Text(notice, style: muted),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
