import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// Blue card of the payslip: "К выплате · 4 860 TJS" and when it was approved or paid.
class PayslipHeroCard extends StatelessWidget {
  const PayslipHeroCard({super.key, required this.payslip});

  final Payslip payslip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final when = payslip.paidDate != null
        ? l10n.salaryPaidOn(formatDate(payslip.paidDate))
        : payslip.approvedDate != null
        ? '${l10n.payslipApprovedOn(formatDate(payslip.approvedDate))} · ${l10n.payslipAwaitingPayment}'
        : null;

    return EdgePressable(
      onTap: null,
      face: colors.primaryFill,
      edge: colors.primaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.payslipToPay,
              style: textTheme.bodySmall?.copyWith(
                color: onFace,
                fontWeight: FontWeight.w700,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                formatTjs(payslip.netAmount),
                style: textTheme.headlineMedium?.copyWith(color: onFace),
              ),
            ),
            RoundedPayoutNote(
              netAmount: payslip.netAmount,
              roundedNetAmount: payslip.roundedNetAmount,
              color: onFace,
            ),
            if (when != null)
              Text(when, style: textTheme.bodySmall?.copyWith(color: onFace)),
          ],
        ),
      ),
    );
  }
}
