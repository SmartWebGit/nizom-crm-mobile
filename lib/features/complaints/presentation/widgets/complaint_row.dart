import 'package:lucide_icons_flutter/lucide_icons.dart';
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

/// The name of what the complaint is about: a salary payout, a known wallet operation, or a
/// neutral fallback (never leaks raw backend keys like `ManualExpense`).
String complaintOperationLabel(AppLocalizations l10n, ReceiptComplaint item) {
  if (item.isPayout) return l10n.complaintsPayout;
  final kind = WalletOperation.fromKey(item.operationType);
  return kind.label(l10n) ?? l10n.walletOperationOther;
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
    final kind = complaintOperationLabel(l10n, complaint);
    final name = complaint.personName;
    return AppTile(
      title: name ?? kind,
      leading: AppIconSquare(
        icon: complaint.isPayout
            ? LucideIcons.banknote
            : WalletOperation.fromKey(complaint.operationType).icon,
        background: tone.background,
        foreground: tone.foreground,
      ),
      // Without a name the title already says what it is: then only the sum is left to add.
      subtitle: [
        if (name != null || amount != null)
          [
            if (name != null) kind,
            if (amount != null) formatTjs(amount),
          ].join(' · '),
        if (complaint.text.isNotEmpty) complaint.text,
      ].join('\n'),
      subtitleMaxLines: 4,
      state: complaint.resolved ? TileState.normal : TileState.attention,
      bottom: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s2),
        child: Row(
          children: [
            StatusBadge(
              label: complaint.resolved
                  ? l10n.complaintsRowResolved
                  : l10n.complaintsRowNew,
              tone: complaint.resolved
                  ? StatusTone.success
                  : StatusTone.warning,
            ),
            const SizedBox(width: AppSpacing.s2),
            Expanded(
              child: Text(
                formatDateTime(complaint.createdAt),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
      onTap: skeleton ? null : onTap,
    );
  }
}
