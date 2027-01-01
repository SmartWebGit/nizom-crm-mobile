import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category.dart';
import 'package:nizom_crm_mobile/core/enums/transaction_category_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_flow_filter.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The search box and the period and payment method chips above the income or expenses.
class CashFlowFiltersBar extends ConsumerWidget {
  const CashFlowFiltersBar({super.key, required this.type});

  final CashFlowType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(cashFlowFilterProvider(type));
    final controller = ref.read(cashFlowFilterProvider(type).notifier);

    final options = ref.watch(cashFlowOptionsProvider(type));

    return AppFilterBar(
      searchHint: l10n.cashSearchHint,
      searchInitial: filter.search,
      onSearch: controller.setSearch,
      onReset: filter.hasChips ? controller.resetChips : null,
      chips: [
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
        // The period's own choices: a chip with nothing to offer is not drawn.
        if (options.cashiers.isNotEmpty)
          FilterOptionChip<int>(
            title: l10n.cashCashierFilter,
            value: filter.cashierId,
            options: [
              for (final cashier in options.cashiers)
                FilterOption(value: cashier.id, label: cashier.name),
            ],
            onChanged: controller.setCashier,
          ),
        if (options.kinds.isNotEmpty)
          FilterOptionChip<String>(
            title: l10n.cashKindFilter,
            value: filter.kind,
            options: [
              for (final kind in options.kinds)
                FilterOption(
                  value: kind.key,
                  label: cashKindKeyLabel(l10n, kind.key, kind.label),
                ),
            ],
            onChanged: controller.setKind,
          ),
        if (options.categories.isNotEmpty)
          FilterOptionChip<TransactionCategory>(
            title: l10n.cashCategoryFilter,
            value: filter.category,
            options: [
              for (final category in options.categories)
                FilterOption(value: category, label: category.label(l10n)),
            ],
            onChanged: controller.setCategory,
          ),
      ],
    );
  }
}
