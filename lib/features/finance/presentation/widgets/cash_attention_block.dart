import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/finance/domain/cash_control.dart';
import 'package:nizom_crm_mobile/features/finance/presentation/cash_tab.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Needs a look" of the cash control's summary: each counter is a row that opens its tab
/// ([onOpen]); the open complaints open their own screen ([onOpenComplaints]). The manager's home
/// shows the same block under its own [title].
class CashAttentionBlock extends StatelessWidget {
  const CashAttentionBlock({
    super.key,
    required this.summary,
    required this.onOpen,
    required this.onOpenComplaints,
    this.title,
  });

  final CashControlSummary summary;
  final ValueChanged<CashTab> onOpen;
  final VoidCallback onOpenComplaints;

  /// "Needs a look" when not given.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.warning);
    final rows = <(String, int, IconData, VoidCallback)>[
      (
        l10n.cashOpenComplaints,
        summary.openComplaints,
        LucideIcons.messageSquareWarning,
        onOpenComplaints,
      ),
      (
        l10n.cashSmsProblems,
        summary.smsProblems,
        LucideIcons.messageSquareOff,
        () => onOpen(CashTab.sms),
      ),
      (
        l10n.cashSuspiciousPhones,
        summary.suspiciousPhones,
        LucideIcons.phoneOff,
        () => onOpen(CashTab.phones),
      ),
      (
        l10n.cashChargeAnomalies,
        summary.chargeAnomalies,
        LucideIcons.triangleAlert,
        () => onOpen(CashTab.anomalies),
      ),
      (
        l10n.cashAttendingNotPaying,
        summary.attendingNotPaying,
        LucideIcons.userX,
        () => onOpen(CashTab.attending),
      ),
    ].where((row) => row.$2 > 0).toList();
    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s4),
        SectionDivider(label: title ?? l10n.cashNeedsLook),
        const SizedBox(height: AppSpacing.s2),
        for (final (label, count, icon, onTap) in rows) ...[
          AppTile(
            title: label,
            onTap: onTap,
            state: TileState.attention,
            leading: AppIconSquare(
              icon: icon,
              background: tone.background,
              foreground: tone.foreground,
            ),
            trailing: StatusBadge(label: '$count', tone: StatusTone.warning),
            showChevron: true,
          ),
          const SizedBox(height: AppSpacing.s1h),
        ],
      ],
    );
  }
}
