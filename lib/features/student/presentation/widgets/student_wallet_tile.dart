import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_covers_due.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The wallet in one row on the student's home: the balance on the right, what is due under the
/// title. Only money the student still has to bring is the "attention" row; a sum the balance
/// already covers reads "Will be charged from the balance". Opens the wallet history.
class StudentWalletTile extends StatelessWidget {
  const StudentWalletTile({
    super.key,
    required this.wallet,
    required this.payment,
    required this.onTap,
  });

  /// `null` when the center has no wallet for this student.
  final StudentWalletAccount? wallet;
  final StudentPaymentSummary payment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final due = payment.totalDue;
    final account = wallet;
    // A sum the wallet already covers is charged by itself: nothing to bring, no alarm.
    final mustPay = due > 0 && !walletCoversDue(account, payment);
    final tone = colors.soft(mustPay ? AppTone.warning : AppTone.success);

    return AppTile(
      title: l10n.studentWalletTitle,
      subtitle: due <= 0
          ? l10n.studentAllPaid
          : mustPay
          ? '${l10n.studentToPay}: ${formatTjs(due)}'
          : l10n.studentWalletWillCharge(formatTjs(due)),
      state: mustPay ? TileState.attention : TileState.normal,
      onTap: onTap,
      showChevron: true,
      leading: AppIconSquare(
        icon: LucideIcons.wallet,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: account == null
          ? null
          : Text(
              formatTjs(account.balance),
              maxLines: 1,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
    );
  }
}
