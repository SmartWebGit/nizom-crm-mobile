import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_covers_due.dart';
import 'package:nizom_crm_mobile/features/student/presentation/widgets/wallet_due_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// "To pay" on the wallet screen: the debts of past months (oldest first), then this month's
/// charge of every group, paid ones too, so the student sees what each group costs and until when.
/// When the balance already covers the sum, a line says it is charged by itself.
class StudentDueSection extends StatelessWidget {
  const StudentDueSection({
    super.key,
    required this.wallet,
    required this.payment,
  });

  final StudentWalletAccount? wallet;
  final StudentPaymentSummary payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final past = [
      for (final item in payment.previousDebtItems)
        if (!item.isPaid) item,
    ];
    // An older server sends the past months' debt only as one sum: it is one row then.
    final pastSum =
        payment.previousDebtItems.isEmpty && payment.previousDebt > 0
        ? StudentPaymentItem(
            groupName: '',
            originalAmount: payment.previousDebt,
            discountAmount: 0,
            paidAmount: 0,
            balance: payment.previousDebt,
            isOverdue: true,
          )
        : null;
    final covered = payment.totalDue > 0 && walletCoversDue(wallet, payment);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.studentToPay),
        if (covered) ...[
          Text(
            l10n.walletCoveredHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
        if (pastSum == null && past.isEmpty && payment.items.isEmpty)
          EmptyState(message: l10n.studentPaymentEmpty)
        else ...[
          if (pastSum != null)
            WalletDueRow(item: pastSum, title: l10n.studentPreviousDebt),
          for (final (index, row) in [
            for (final item in past) (item, true),
            for (final item in payment.items) (item, false),
          ].indexed) ...[
            if (index > 0 || pastSum != null)
              const SizedBox(height: AppSpacing.s1h),
            WalletDueRow(item: row.$1, pastMonth: row.$2),
          ],
        ],
      ],
    );
  }
}
