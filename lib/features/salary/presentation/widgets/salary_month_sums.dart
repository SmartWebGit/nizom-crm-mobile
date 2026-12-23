import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_month_sums.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/providers/salary_providers.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// What the month's money is made of: earned, bonuses, fines, advances and what is left to pay (the
/// web's cards above its table). Lines with nothing in them stay out; a month with nothing counted
/// has no block at all.
class SalaryMonthSums extends ConsumerWidget {
  const SalaryMonthSums({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(salaryMonthSumsProvider);
    return AsyncBlock<PayrollMonthSums>(
      value: value,
      isSecondary: true,
      // Another month: the sums of the one before must not stand under its name.
      skipLoadingOnRefresh: !value.isReloading,
      isEmpty: (sums) => sums.gross == 0 && sums.net == 0,
      onRetry: () => ref.invalidate(salaryMonthSumsProvider),
      loading: const SkeletonBox(height: 120, radius: AppRadius.lg),
      data: (sums) => AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        child: Column(
          children: [
            FinanceLine(
              label: l10n.salaryAmountGross,
              value: formatTjs(sums.gross),
            ),
            for (final (label, amount) in [
              // Already in the sum above: the line only names its share.
              (l10n.salarySumBonuses, sums.bonuses),
              (l10n.salarySumFines, -sums.fines),
              (l10n.salarySumAdvances, -sums.advances),
            ])
              if (amount != 0)
                FinanceLine(label: label, value: formatTjs(amount)),
            FinanceLine(
              label: l10n.payslipToPay,
              value: formatTjs(sums.net),
              strong: true,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: RoundedPayoutNote(
                netAmount: sums.net,
                roundedNetAmount: sums.roundedNet,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
