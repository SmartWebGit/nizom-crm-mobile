import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control_issues.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_issues_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_anomaly_row.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_anomaly_sheet.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_tab_hint.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// The "Charge errors" tab of the cash control: monthly charges that look wrong, with no pages.
class CashAnomaliesList extends ConsumerWidget {
  const CashAnomaliesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CashTabHint(text: l10n.cashAnomaliesHint),
        Expanded(
          child: AppRefresh(
            onRefresh: () {
              ref.invalidate(cashControlSummaryProvider);
              return ref.refresh(cashChargeAnomaliesProvider.future);
            },
            child: AsyncValueView<List<ChargeAnomaly>>(
              value: ref.watch(cashChargeAnomaliesProvider),
              onRetry: () => ref.invalidate(cashChargeAnomaliesProvider),
              loading: const SkeletonTileList(itemCount: 4),
              data: (anomalies) => anomalies.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      children: [
                        EmptyState(
                          message: l10n.cashAnomaliesEmpty,
                          framed: false,
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.s2),
                      itemCount: anomalies.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.s1h),
                      itemBuilder: (context, index) => CashAnomalyRow(
                        anomaly: anomalies[index],
                        onTap: () =>
                            CashAnomalySheet.show(context, anomalies[index]),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
