import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/domain/payslip.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/salary_labels.dart';
import 'package:nizom_crm_mobile/features/salary/presentation/widgets/salary_payout_card.dart';

/// Blue card of the payslip: "К выплате · 4 860 TJS" and when it was approved or paid.
class PayslipHeroCard extends StatelessWidget {
  const PayslipHeroCard({super.key, required this.payslip});

  final Payslip payslip;

  @override
  Widget build(BuildContext context) {
    return SalaryPayoutCard(
      netAmount: payslip.netAmount,
      roundedNetAmount: payslip.roundedNetAmount,
      caption: salaryPayoutCaption(
        context.l10n,
        approvedDate: payslip.approvedDate,
        paidDate: payslip.paidDate,
      ),
    );
  }
}
