import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group_option.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/providers/group_pickers_provider.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';

/// The chips above the forgiven debts, as the web's journal: the period (all time by default)
/// and the group. While the groups load (or fail) the chip simply has no options.
class DebtWriteOffsFiltersBar extends ConsumerWidget {
  const DebtWriteOffsFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(debtWriteOffsPeriodProvider);
    final groupId = ref.watch(debtWriteOffsGroupProvider);
    final groups =
        ref.watch(anyStatusGroupOptionsProvider).value ?? const <GroupOption>[];
    return AppFilterBar(
      onReset: period != null || groupId != null
          ? () {
              ref.read(debtWriteOffsPeriodProvider.notifier).set(null);
              ref.read(debtWriteOffsGroupProvider.notifier).set(null);
            }
          : null,
      chips: [
        FinancePeriodChip(
          value: period,
          allTime: true,
          onChanged: ref.read(debtWriteOffsPeriodProvider.notifier).set,
        ),
        FilterOptionChip<int>(
          title: l10n.filterGroup,
          value: groupId,
          options: [
            for (final group in groups)
              FilterOption(value: group.id, label: group.name),
          ],
          onChanged: ref.read(debtWriteOffsGroupProvider.notifier).set,
        ),
      ],
    );
  }
}
