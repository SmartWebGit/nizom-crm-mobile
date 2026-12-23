import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/rounded_payout_note.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The big plate of a month's pay, the same for the person (the payslip) and for the manager (the
/// record): "К выплате · 4 860 TJS", the rounded sum and [caption], when it was approved or paid.
/// Blue; red when the sum is below zero and there is nothing to pay out.
class SalaryPayoutCard extends StatelessWidget {
  const SalaryPayoutCard({
    super.key,
    required this.netAmount,
    this.roundedNetAmount,
    this.caption,
  });

  final num netAmount;
  final num? roundedNetAmount;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final negative = netAmount < 0;
    return EdgePressable(
      onTap: null,
      face: negative ? colors.errorFill : colors.primaryFill,
      edge: negative ? colors.errorEdge : colors.primaryEdge,
      borderRadius: AppRadius.lgBorder,
      edgeHeight: 4,
      semanticsButton: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.payslipToPay,
              style: textTheme.bodySmall?.copyWith(
                color: onFace,
                fontWeight: FontWeight.w700,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                formatTjs(netAmount),
                style: textTheme.headlineMedium?.copyWith(color: onFace),
              ),
            ),
            RoundedPayoutNote(
              netAmount: netAmount,
              roundedNetAmount: roundedNetAmount,
              color: onFace,
            ),
            if (caption case final caption?)
              Text(
                caption,
                style: textTheme.bodySmall?.copyWith(color: onFace),
              ),
          ],
        ),
      ),
    );
  }
}
