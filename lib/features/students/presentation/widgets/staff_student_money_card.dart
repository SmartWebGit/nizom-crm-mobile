import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_figure.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_payment_summary.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_wallet_account.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_covers_due.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The student's money as staff answer a parent on the phone: what is on the wallet (and its
/// account number) and what is left to pay, until when (red once the date has passed). Under them,
/// how much of it is an old debt, or that the wallet will pay by itself. Per group it is in the tab
/// "Payment".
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
    final active = account != null && account.isActive;
    final theme = Theme.of(context);
    final notes = [
      if (active &&
          owes &&
          account.balance > 0 &&
          account.balance < payment.totalDue)
        l10n.staffStudentShortfall(
          formatTjs(payment.totalDue - account.balance),
        ),
      if (payment.previousDebt > 0)
        l10n.studentPreviousDebtIncluded(formatTjs(payment.previousDebt)),
      if (owes && due != null && walletCoversDue(account, payment))
        l10n.studentAutoCharge(formatDayMonthShort(l10n, due)),
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DeskFigure(
                  label: l10n.studentWalletBalance,
                  value: active
                      ? formatTjs(account.balance)
                      : l10n.studentWalletInactive,
                  hint: active && account.accountCode.isNotEmpty
                      ? l10n.studentWalletAccountNumber(account.accountCode)
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: DeskFigure(
                  label: l10n.staffStudentToPay,
                  value: owes
                      ? formatTjs(payment.totalDue)
                      : l10n.studentAllPaid,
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
          for (final note in notes) ...[
            const SizedBox(height: AppSpacing.s1h),
            Text(
              note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
