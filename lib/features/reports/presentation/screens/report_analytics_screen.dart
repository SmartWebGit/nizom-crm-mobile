import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/reports/domain/report_analytics.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/providers/reports_providers.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/analytics_body.dart';
import 'package:nizom_crm_mobile/features/reports/presentation/widgets/download_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// "Analytics" (web `/reports/analytics`): the period's main figures beside the period before —
/// money, tuition and debts, students, attendance, applications — and where the money came from and
/// went. A figure opens the report with the rows behind it; the key in the header gives the whole
/// page as a PDF.
class ReportAnalyticsScreen extends ConsumerWidget {
  const ReportAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(analyticsPeriodProvider);
    final provider = periodAnalyticsProvider(period);
    final analytics = ref.watch(provider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.reportsAnalyticsTitle),
        actions: [
          if (analytics.hasValue)
            DownloadButton(
              choices: [
                (
                  label: l10n.reportsPdf,
                  icon: LucideIcons.fileText,
                  load: () =>
                      ref.read(reportsActionsProvider).analyticsPdf(period),
                ),
              ],
            ),
          const SizedBox(width: AppSpacing.screenH),
        ],
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(provider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FinancePeriodChip(
                maxDays: ReportAnalytics.maxDays,
                value: period,
                onChanged: (period) {
                  if (period != null) {
                    ref.read(analyticsPeriodProvider.notifier).set(period);
                  }
                },
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<ReportAnalytics>(
              value: analytics,
              onRetry: () => ref.invalidate(provider),
              loading: const SkeletonBox(height: 320),
              data: (analytics) => AnalyticsBody(analytics: analytics),
            ),
          ],
        ),
      ),
    );
  }
}
