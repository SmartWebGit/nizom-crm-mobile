import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One payslip line: a "+" (accrued) or "−" (deducted) tile, the title, how it was counted and
/// why, and the sum in the line's color.
class PayslipLineTile extends StatelessWidget {
  const PayslipLineTile({
    super.key,
    required this.line,
    required this.deduction,
  });

  final PayslipLine line;
  final bool deduction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    // A deduction takes money away, unless it is negative (a minus carried to next month gives it
    // back); a manual accrual line may be negative too.
    final takesAway = deduction ? line.amount >= 0 : line.amount < 0;
    final tone = colors.soft(takesAway ? AppTone.error : AppTone.success);
    final sum = '${takesAway ? '−' : '+'}${formatTjs(line.amount.abs())}';
    final subtitle = [?line.details, ?line.note].join(' · ');

    return AppTile(
      title: line.title,
      titleMaxLines: 2,
      subtitle: subtitle.isEmpty ? null : subtitle,
      leading: Container(
        width: AppSizes.avatar,
        height: AppSizes.avatar,
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: AppRadius.avatarBorder,
        ),
        child: Icon(
          takesAway ? Icons.remove_rounded : Icons.add_rounded,
          size: 18,
          color: tone.foreground,
        ),
      ),
      trailing: Text(
        sum,
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: tone.foreground,
        ),
      ),
    );
  }
}
