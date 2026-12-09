import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_method_label.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/student/domain/wallet_log.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One line of the wallet history: what it was (by its kind, not the server's caption), when and
/// how, and the signed sum on the right, green for money in. A cancelled operation is crossed out
/// with the reason under it.
class WalletLogRow extends StatelessWidget {
  const WalletLogRow({super.key, required this.log});

  final WalletLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final theme = Theme.of(context);
    final income = log.amount > 0;
    final tone = colors.soft(
      log.isReversed
          ? AppTone.neutral
          : (income ? AppTone.success : AppTone.info),
    );
    final reason = log.reversalReason;
    final method = log.paymentMethod?.label(l10n);
    // Only a charge's and a discount's note says something to the student (the month and the
    // group); others hold service text ("cash: …", "AntiGravity Reversal for #905").
    final note =
        log.operation == WalletOperation.monthlyCharge ||
            log.operation == WalletOperation.discount
        ? log.note
        : null;
    final sign = income ? '+' : (log.amount < 0 ? '−' : '');

    return AppTile(
      title: log.operation.label(l10n) ?? log.type ?? l10n.walletOperationOther,
      subtitle: [
        [formatDateTime(log.createdAt), ?method].join(' · '),
        ?note,
        if (log.isReversed)
          reason == null
              ? l10n.walletReversed
              : l10n.walletReversedBecause(reason)
        // The cancelling line itself: why the cash desk cancelled.
        else if (log.operation == WalletOperation.reversal)
          ?reason,
      ].join('\n'),
      subtitleMaxLines: 4,
      leading: AppIconSquare(
        icon: log.operation.icon,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: Text(
        '$sign${formatTjs(log.amount.abs())}',
        maxLines: 1,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: log.isReversed
              ? theme.colorScheme.onSurfaceVariant
              : (income ? colors.soft(AppTone.success).foreground : null),
          decoration: log.isReversed ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
