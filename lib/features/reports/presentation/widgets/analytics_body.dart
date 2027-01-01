import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/reports/domain/analytics_group.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/analytics_group_text.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_chart_block.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_figure_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/kpi_grid.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// The analytics of a period: which period it is compared with, the figures by group (money,
/// payments, students, applications), then the money charts and the server's note.
class AnalyticsBody extends ConsumerWidget {
  const AnalyticsBody({super.key, required this.analytics});

  final ReportAnalytics analytics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final withSalary = can(
      ref.watch(currentRoleProvider),
      AppAction.salaryView,
    );
    final notice = analytics.notice;
    final previousFrom = analytics.previousFrom;
    final previousTo = analytics.previousTo;
    const gap = SizedBox(height: AppSpacing.s2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (previousFrom != null && previousTo != null)
          Text(
            l10n.reportsComparedWith(
              formatDate(previousFrom) == formatDate(previousTo)
                  ? formatDate(previousFrom)
                  : '${formatDate(previousFrom)} — ${formatDate(previousTo)}',
            ),
            style: muted,
          ),
        for (final (:group, :cards) in AnalyticsGroup.split(
          analytics.cards,
        )) ...[
          const SizedBox(height: AppSpacing.s3),
          SectionDivider(label: group.label(l10n)),
          gap,
          KpiGrid(
            children: [
              for (final card in cards)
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
        ],
        for (final chart in analytics.charts)
          AnalyticsChartBlock(chart: chart, withSalary: withSalary),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.s3),
          Text(notice, style: muted),
        ],
      ],
    );
  }
}
