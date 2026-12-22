import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/finance_line.dart';
import 'package:nizom_crm_mobile/features/salary/domain/payroll_close.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The month in figures: how many people, what waits for approval, what is left to pay.
class SalaryTotalsCard extends StatelessWidget {
  const SalaryTotalsCard({super.key, required this.totals});

  final PayrollCloseTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        children: [
          FinanceLine(
            label: l10n.salaryTotalPeople,
            value: '${totals.staffCount}',
          ),
          FinanceLine(
            label: l10n.salaryTotalNotCalculated,
            value: '${totals.notCalculatedCount}',
          ),
          FinanceLine(
            label: l10n.salaryTotalToApprove(totals.calculatedCount),
            value: formatTjs(totals.calculatedNetAmount),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: RoundedPayoutNote(
              netAmount: totals.calculatedNetAmount,
              roundedNetAmount: totals.calculatedRoundedNetAmount,
            ),
          ),
          FinanceLine(
            label: l10n.salaryTotalToPay(totals.approvedCount),
            value: formatTjs(totals.approvedNetAmount),
          ),
          FinanceLine(
            label: l10n.salaryTotalPaid(totals.paidCount),
            value: formatTjs(totals.paidNetAmount),
            strong: true,
          ),
        ],
      ),
    );
  }
}
