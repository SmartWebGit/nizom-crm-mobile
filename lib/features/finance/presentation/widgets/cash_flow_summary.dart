import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/enums/cash_flow_type.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/cash_flow_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/providers/debt_write_offs_providers.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_totals_card.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/written_off_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_reveal.dart';

/// What stands over the lines of the income or expenses and scrolls away with them: the period's
/// totals and, for the income, the debts forgiven in the period (nothing while there are none,
/// while they load and for those who may not see the journal).
class CashFlowSummary extends ConsumerWidget {
  const CashFlowSummary({super.key, required this.type});

  final CashFlowType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(cashFlowTotalsProvider(type));
    final showTotals =
        totals != null &&
        (totals.count > 0 ||
            totals.totalAmount != 0 ||
            totals.reversedAmount != 0);
    // Read while the totals load too: a new search must not ask for the same period again.
    final writtenOff = _writtenOff(ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppReveal(
          child: showTotals
              ? CashFlowTotalsCard(type: type, totals: totals)
              : null,
        ),
        AppReveal(child: totals == null ? null : writtenOff),
      ],
    );
  }

  Widget? _writtenOff(WidgetRef ref) {
    if (type != CashFlowType.income ||
        !can(ref.watch(currentRoleProvider), AppAction.debtWriteOffsView)) {
      return null;
    }
    final period = ref.watch(cashFlowFilterProvider(type)).period;
    final writtenOff = ref.watch(periodWriteOffsProvider(period)).value;
    if (writtenOff == null || writtenOff.count == 0) return null;
    final range = period.range();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s2),
      child: WrittenOffTile(
        from: range.from,
        to: range.to,
        amount: writtenOff.amount,
        count: writtenOff.count,
      ),
    );
  }
}
