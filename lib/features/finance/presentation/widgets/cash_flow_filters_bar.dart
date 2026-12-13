import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/search_field.dart';

/// The search box and the period and payment method chips above the income or expenses.
class CashFlowFiltersBar extends ConsumerWidget {
  const CashFlowFiltersBar({super.key, required this.type});

  final CashFlowType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(cashFlowFilterProvider(type));
    final controller = ref.read(cashFlowFilterProvider(type).notifier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: l10n.cashSearchHint,
            onChanged: controller.setSearch,
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              FinancePeriodChip(
                value: filter.period,
                onChanged: (period) {
                  if (period != null) controller.setPeriod(period);
                },
              ),
              FilterOptionChip<CashFlowMethodFilter>(
                title: l10n.cashMethodTitle,
                value: filter.method,
                options: [
                  for (final method in CashFlowMethodFilter.values)
                    FilterOption(value: method, label: method.label(l10n)),
                ],
                onChanged: controller.setMethod,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
