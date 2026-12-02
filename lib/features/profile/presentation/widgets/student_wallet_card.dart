import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';

/// Wallet & payments hero card of the student profile.
///
/// Deliberately the only filled card on the screen (`primaryFill` with white text, like the main
/// button): money is the thing a student comes to the profile for, so it must stand out from the
/// white info cards. The balance is the largest text in the block, the debt sits under it.
class StudentWalletCard extends StatelessWidget {
  const StudentWalletCard({
    super.key,
    required this.wallet,
    required this.payment,
  });

  /// `null` when the center has no wallet account for this student.
  final StudentWalletAccount? wallet;
  final StudentPaymentSummary payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final onFill = theme.colorScheme.onPrimary;
    final hasDebt = payment.totalDue > 0;
    final toPayText = hasDebt
        ? formatTjs(payment.totalDue)
        : l10n.studentAllPaid;
    final account = wallet;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: context.appColors.primaryFill,
        borderRadius: AppRadius.lgBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.chip,
                height: AppSizes.chip,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appColors.heroPlate(
                    context.appColors.primaryFill,
                  ),
                  borderRadius: AppRadius.mdBorder,
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: onFill,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  l10n.studentWalletAndPayments,
                  style: theme.textTheme.titleSmall?.copyWith(color: onFill),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            l10n.studentWalletBalance,
            style: theme.textTheme.bodySmall?.copyWith(color: onFill),
          ),
          const SizedBox(height: AppSpacing.s1),
          if (account != null)
            Text(
              formatTjs(account.balance),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: onFill,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          else
            Text(
              profileUnspecifiedLabel(l10n, ProfileFieldKind.walletBalance),
              style: theme.textTheme.bodySmall?.copyWith(
                color: onFill,
                fontWeight: FontWeight.w400,
              ),
            ),
          if (account != null && !account.isActive) ...[
            const SizedBox(height: AppSpacing.s1),
            Text(
              l10n.studentWalletInactive,
              style: theme.textTheme.bodySmall?.copyWith(color: onFill),
            ),
          ],
          const SizedBox(height: AppSpacing.s4),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            decoration: BoxDecoration(
              color: context.appColors.heroInset(context.appColors.primaryFill),
              borderRadius: AppRadius.mdBorder,
            ),
            child: Row(
              children: [
                Icon(
                  hasDebt
                      ? Icons.schedule_outlined
                      : Icons.check_circle_outline,
                  size: 18,
                  color: onFill,
                ),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    l10n.studentToPay,
                    style: theme.textTheme.bodyMedium?.copyWith(color: onFill),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.s2),
                Flexible(
                  child: Text(
                    toPayText,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: onFill,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
