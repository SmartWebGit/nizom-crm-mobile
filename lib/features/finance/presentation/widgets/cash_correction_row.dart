import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/finance_labels.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/widgets/cash_flow_amount.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One cancellation, refund, correction or discount: whose, what, who made it and why; for a
/// cancellation, what it undid and who had made that.
class CashCorrectionRow extends StatelessWidget {
  const CashCorrectionRow({super.key, required this.correction, this.onTap});

  final CashCorrection correction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kind = correction.kind;
    final who = correction.performedByName;
    final original = correction.original;
    final originalKind = original == null
        ? null
        : WalletOperation.fromKey(original.type).label(l10n);
    final tone = context.appColors.soft(
      kind == CashCorrectionKind.reversal ? AppTone.warning : AppTone.neutral,
    );
    return AppTile(
      title:
          correction.studentName ??
          kind?.label(l10n) ??
          l10n.walletOperationOther,
      subtitle: [
        [
          ?kind?.label(l10n),
          formatDateTime(correction.createdAt),
          if (who != null) l10n.walletCashier(who),
        ].join(' · '),
        ?correction.reason,
        if (original != null)
          l10n.cashCorrectionOf(
            [?originalKind, formatTjs(original.amount.abs())].join(' '),
            original.cashierName ?? '—',
          ),
      ].join('\n'),
      subtitleMaxLines: 4,
      leading: AppIconSquare(
        icon: kind == CashCorrectionKind.reversal
            ? LucideIcons.undo2
            : LucideIcons.slidersHorizontal,
        background: tone.background,
        foreground: tone.foreground,
      ),
      trailing: CashFlowAmount(amount: correction.amount),
      onTap: onTap,
    );
  }
}
