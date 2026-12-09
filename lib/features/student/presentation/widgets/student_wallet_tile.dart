import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// The wallet in one row on the student's home: the balance on the right, what is due under the
/// title (a debt is the "attention" row). Opens the wallet history.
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
    final hasDebt = payment.totalDue > 0;
    final tone = colors.soft(hasDebt ? AppTone.warning : AppTone.success);
    final account = wallet;

    return AppTile(
      title: l10n.studentWalletTitle,
      subtitle: hasDebt
          ? '${l10n.studentToPay}: ${formatTjs(payment.totalDue)}'
          : l10n.studentAllPaid,
      state: hasDebt ? TileState.attention : TileState.normal,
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
