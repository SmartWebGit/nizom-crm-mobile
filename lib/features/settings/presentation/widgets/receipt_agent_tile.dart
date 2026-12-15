import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One printer of the branch: its name, the Windows printer and version, online or when last.
class ReceiptAgentTile extends StatelessWidget {
  const ReceiptAgentTile({super.key, required this.agent, this.onTap});

  final ReceiptAgent agent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final printer = agent.printerName;
    final version = agent.appVersion;
    final seen = agent.lastSeenAt;
    return AppTile(
      title: agent.name,
      subtitle: [
        if (printer != null) l10n.settingsPrinterWindows(printer),
        if (version != null) l10n.settingsPrinterVersion(version),
      ].join(' · '),
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusBadge(
            label: agent.isOnline
                ? l10n.settingsPrinterOnline
                : l10n.settingsPrinterOffline,
            tone: agent.isOnline ? AppTone.success : AppTone.neutral,
            icon: agent.isOnline ? LucideIcons.wifi : LucideIcons.wifiOff,
          ),
          if (!agent.isOnline && seen != null)
            Text(
              l10n.settingsPrinterLastSeen(formatDateTime(seen)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}
