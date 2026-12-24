import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/monthly_trend.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/trend_metric.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:nizom_crm_mobile/features/dashboard/presentation/widgets/monthly_trends_view.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_choice_chips.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_segmented.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_select.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "How we grow" (the web's monthly trends on `/dashboard/finance`): money, collection, students
/// and attendance month by month over the last 6, 12 or 24 months. The 24 months load once; the
/// range is cut on the phone.
class DashboardTrendsScreen extends ConsumerStatefulWidget {
  const DashboardTrendsScreen({super.key});

  @override
  ConsumerState<DashboardTrendsScreen> createState() =>
      _DashboardTrendsScreenState();
}

class _DashboardTrendsScreenState extends ConsumerState<DashboardTrendsScreen> {
  TrendMetric _metric = TrendMetric.money;

  static const _ranges = [6, 12, 24];

  String _metricLabel(AppLocalizations l10n, TrendMetric metric) =>
      switch (metric) {
        TrendMetric.money => l10n.dashboardTrendMoney,
        TrendMetric.collection => l10n.dashboardTrendCollection,
        TrendMetric.students => l10n.dashboardTrendStudents,
        TrendMetric.attendance => l10n.dashboardTrendAttendance,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = ref.watch(trendRangeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        title: Text(l10n.dashboardTrendsTitle),
      ),
      body: AppRefresh(
        onRefresh: () => ref.refresh(monthlyTrendsProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: context.screenPadding,
          children: [
            AppSegmented<int>(
              segments: [
                for (final months in _ranges)
                  AppSegment(
                    value: months,
                    label: l10n.dashboardLastMonths(months),
                  ),
              ],
              selected: range,
              onChanged: ref.read(trendRangeProvider.notifier).set,
            ),
            const SizedBox(height: AppSpacing.s3),
            AppChoiceChips<TrendMetric>(
              label: l10n.dashboardTrendWhat,
              options: [
                for (final metric in TrendMetric.values)
                  AppSelectOption(
                    value: metric,
                    label: _metricLabel(l10n, metric),
                  ),
              ],
              value: _metric,
              onChanged: (metric) => setState(() => _metric = metric),
            ),
            const SizedBox(height: AppSpacing.s3),
            AsyncBlock<List<MonthlyTrend>>(
              value: ref.watch(monthlyTrendsProvider),
              onRetry: () => ref.invalidate(monthlyTrendsProvider),
              isEmpty: (months) => months.isEmpty,
              emptyIcon: LucideIcons.chartLine,
              loading: const SkeletonBox(height: 320),
              data: (months) => MonthlyTrendsView(
                months: months.length > range
                    ? months.sublist(months.length - range)
                    : months,
                metric: _metric,
                withSalary: can(
                  ref.watch(currentRoleProvider),
                  AppAction.salaryView,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
