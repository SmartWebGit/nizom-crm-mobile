import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_control_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_chip_key.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The chips over the cash control: the period for every tab, then the ones of the open [tab]
/// (cashier, payment way, receipt, kind of cancellation).
class CashControlFilters extends ConsumerWidget {
  const CashControlFilters({super.key, required this.tab});

  final CashTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cashier = ref.watch(cashControlCashierProvider);
    final withoutReceipt = ref.watch(cashWithoutReceiptProvider);
    final method = ref.watch(cashMethodProvider);
    final kind = ref.watch(cashKindProvider);
    final cashiers =
        ref.watch(cashControlSummaryProvider).value?.cashiers ??
        const <CashierTotals>[];
    final cashierOptions = [
      for (final row in cashiers)
        if (row.userId != null && row.name != null)
          FilterOption(value: row.userId!, label: row.name!),
    ];
    final operations = tab == CashTab.operations;
    // Only the chips of the open tab count: "Reset" does not light up for a hidden one.
    final isSet =
        (tab.hasCashierFilter && cashier != null) ||
        (operations && (withoutReceipt || method != null)) ||
        (tab == CashTab.corrections && kind != null);
    return AppFilterBar(
      onReset: isSet
          ? () {
              ref.read(cashControlCashierProvider.notifier).set(null);
              ref.read(cashWithoutReceiptProvider.notifier).set(false);
              ref.read(cashMethodProvider.notifier).set(null);
              ref.read(cashKindProvider.notifier).set(null);
            }
          : null,
      chips: [
        FinancePeriodChip(
          value: ref.watch(cashControlPeriodProvider),
          onChanged: (period) {
            if (period != null) {
              ref.read(cashControlPeriodProvider.notifier).set(period);
            }
          },
        ),
        if (tab.hasCashierFilter &&
            (cashierOptions.isNotEmpty || cashier != null))
          FilterOptionChip<int>(
            title: l10n.cashCashierFilter,
            value: cashier,
            options: cashierOptions,
            onChanged: ref.read(cashControlCashierProvider.notifier).set,
          ),
        if (operations)
          FilterOptionChip<CashMethodFilter>(
            title: l10n.cashMethodTitle,
            value: method,
            options: [
              for (final value in CashMethodFilter.values)
                FilterOption(value: value, label: value.label(l10n)),
            ],
            onChanged: ref.read(cashMethodProvider.notifier).set,
          ),
        if (tab == CashTab.corrections)
          FilterOptionChip<CashCorrectionKind>(
            title: l10n.cashKindFilter,
            value: kind,
            options: [
              for (final value in CashCorrectionKind.values)
                FilterOption(value: value, label: value.label(l10n)),
            ],
            onChanged: ref.read(cashKindProvider.notifier).set,
          ),
        if (operations)
          FilterChipKey(
            label: l10n.cashNoReceipt,
            icon: withoutReceipt ? LucideIcons.check : LucideIcons.receiptText,
            active: withoutReceipt,
            semanticLabel: l10n.cashNoReceipt,
            onTap: () => ref
                .read(cashWithoutReceiptProvider.notifier)
                .set(!withoutReceipt),
          ),
      ],
    );
  }
}
