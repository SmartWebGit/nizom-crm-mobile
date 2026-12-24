import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/debt_write_offs_filter.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_period_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_filter_bar.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_option_chip.dart';
import 'package:nizom_crm_mobile/shared/widgets/filter_picked_chip.dart';

/// The chips above the forgiven debts, as the web's journal: the student picked from a row (first,
/// so that it is seen without scrolling the chips), the period (all time by default) and the group,
/// a course group or a cluster group.
class DebtWriteOffsFiltersBar extends ConsumerWidget {
  const DebtWriteOffsFiltersBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final period = ref.watch(debtWriteOffsPeriodProvider);
    final student = ref.watch(debtWriteOffsStudentProvider);
    final group = ref.watch(debtWriteOffsGroupProvider);
    return AppFilterBar(
      onReset: period != null || student != null || group != null
          ? () {
              ref.read(debtWriteOffsPeriodProvider.notifier).set(null);
              ref.read(debtWriteOffsStudentProvider.notifier).set(null);
              ref.read(debtWriteOffsGroupProvider.notifier).set(null);
            }
          : null,
      chips: [
        if (student != null)
          FilterPickedChip(
            label: formatShortName(student.name),
            onClear: () =>
                ref.read(debtWriteOffsStudentProvider.notifier).set(null),
          ),
        FinancePeriodChip(
          value: period,
          allTime: true,
          onChanged: ref.read(debtWriteOffsPeriodProvider.notifier).set,
        ),
        FilterOptionChip<WriteOffGroup>(
          title: l10n.filterGroup,
          value: group,
          options: [
            for (final option in ref.watch(writeOffGroupOptionsProvider))
              FilterOption(
                value: option,
                label: option.name,
                caption: option.isCluster ? l10n.moneyLinkCohort : null,
              ),
          ],
          onChanged: ref.read(debtWriteOffsGroupProvider.notifier).set,
        ),
      ],
    );
  }
}
