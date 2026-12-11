import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_figure.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The student's money as staff answer a parent on the phone: what is on the wallet and what is
/// left to pay, until when (red once the date has passed). Per group it is in the groups below.
class StaffStudentMoneyCard extends StatelessWidget {
  const StaffStudentMoneyCard({
    super.key,
    required this.wallet,
    required this.payment,
  });

  final StudentWalletAccount? wallet;
  final StudentPaymentSummary payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final account = wallet;
    final due = payment.dueDate;
    final owes = payment.totalDue > 0;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: DeskFigure(
              label: l10n.studentWalletBalance,
              value: account == null || !account.isActive
                  ? l10n.studentWalletInactive
                  : formatTjs(account.balance),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: DeskFigure(
              label: l10n.staffStudentToPay,
              value: owes ? formatTjs(payment.totalDue) : l10n.studentAllPaid,
              hint: !owes || due == null
                  ? null
                  : payment.isOverdue
                  ? l10n.staffStudentOverdueSince(
                      formatDayMonthShort(l10n, due),
                    )
                  : l10n.deskDueOn(formatDayMonthShort(l10n, due)),
              color: !owes
                  ? colors.successText
                  : payment.isOverdue
                  ? colors.errorText
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
