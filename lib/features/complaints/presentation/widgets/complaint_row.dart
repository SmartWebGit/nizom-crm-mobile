import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation.dart';
import 'package:nizom_crm_mobile/core/enums/wallet_operation_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/complaints/domain/receipt_complaint.dart';
import 'package:nizom_crm_mobile/l10n/app_localizations.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The name of what the complaint is about: a salary payout, a known wallet operation, or the
/// server's own key as it came.
String complaintOperationLabel(AppLocalizations l10n, ReceiptComplaint item) {
  if (item.isPayout) return l10n.complaintsPayout;
  final kind = WalletOperation.fromKey(item.operationType);
  return kind.label(l10n) ?? item.operationType ?? l10n.walletOperationOther;
}

/// One complaint: who it is about, what and how much, the first words of the client's text and
/// whether it is still open. A tap opens it whole.
class ComplaintRow extends StatelessWidget {
  const ComplaintRow({
    super.key,
    required this.complaint,
    required this.onTap,
    this.skeleton = false,
  });

  final ReceiptComplaint complaint;
  final VoidCallback onTap;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = complaint.amount;
    final tone = context.appColors.soft(
      complaint.resolved ? AppTone.neutral : AppTone.warning,
    );
    return AppTile(
      title: complaint.personName ?? complaintOperationLabel(l10n, complaint),
      leading: AppIconSquare(
        icon: WalletOperation.fromKey(complaint.operationType).icon,
        background: tone.background,
        foreground: tone.foreground,
      ),
      subtitle: [
        [
          complaintOperationLabel(l10n, complaint),
          if (amount != null) formatTjs(amount),
        ].join(' · '),
        complaint.text,
        formatDateTime(complaint.createdAt),
      ].join('\n'),
      subtitleMaxLines: 4,
      state: complaint.resolved ? TileState.normal : TileState.attention,
      bottom: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s2),
        child: Align(
          alignment: Alignment.centerLeft,
          child: complaint.resolved
              ? StatusBadge(
                  label: l10n.complaintsStatusResolved,
                  tone: StatusTone.success,
                )
              : StatusBadge(
                  label: l10n.complaintsStatusNew,
                  tone: StatusTone.warning,
                ),
        ),
      ),
      onTap: skeleton ? null : onTap,
    );
  }
}
