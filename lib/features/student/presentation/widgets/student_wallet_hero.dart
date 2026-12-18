import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_unspecified.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_covers_due.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_rolling_text.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The top of the wallet screen: blue with an edge, like the person's card on the profile. The
/// balance is the largest text; one line under it says whether the student has to bring money. What
/// is due and until when stands in "To pay" below, so the card does not repeat the sum.
class StudentWalletHero extends StatelessWidget {
  const StudentWalletHero({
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
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final onFace = colors.onSuccess;
    final account = wallet;
    final (statusIcon, statusText) = payment.totalDue <= 0
        ? (LucideIcons.circleCheck, l10n.studentAllPaid)
        : walletCoversDue(account, payment)
        ? (LucideIcons.circleCheck, l10n.walletCoveredHint)
        : (LucideIcons.circleAlert, l10n.walletNotCoveredHint);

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
              l10n.studentWalletBalance,
              style: textTheme.bodySmall?.copyWith(color: onFace),
            ),
            const SizedBox(height: AppSpacing.s1),
            AppRollingText(
              account == null
                  ? profileUnspecifiedLabel(
                      l10n,
                      ProfileFieldKind.walletBalance,
                    )
                  : formatTjs(account.balance),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  (account == null
                          ? textTheme.titleMedium
                          : textTheme.headlineMedium)
                      ?.copyWith(color: onFace),
            ),
            if (account != null && !account.isActive) ...[
              const SizedBox(height: AppSpacing.s1),
              Text(
                l10n.studentWalletInactive,
                style: textTheme.bodySmall?.copyWith(color: onFace),
              ),
            ],
            const SizedBox(height: AppSpacing.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(statusIcon, size: 18, color: onFace),
                const SizedBox(width: AppSpacing.s2),
                Expanded(
                  child: Text(
                    statusText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(color: onFace),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
