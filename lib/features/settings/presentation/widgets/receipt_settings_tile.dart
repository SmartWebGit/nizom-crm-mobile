import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_tones.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_settings.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/widgets/receipt_settings_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// "Receipt settings" row: printing on or off and the paper; a tap opens the form.
class ReceiptSettingsTile extends ConsumerWidget {
  const ReceiptSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView<ReceiptSettings>(
      value: ref.watch(receiptSettingsProvider),
      onRetry: () => ref.invalidate(receiptSettingsProvider),
      loading: const SkeletonTileList(itemCount: 1),
      data: (settings) => AppTile(
        title: l10n.settingsReceiptTitle,
        subtitle: l10n.settingsReceiptPaperMm('${settings.paperWidthMm}'),
        leading: const Icon(LucideIcons.receipt),
        bottom: Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusBadge(
            label: settings.isEnabled
                ? l10n.settingsReceiptOn
                : l10n.settingsReceiptOff,
            tone: settings.isEnabled ? AppTone.success : AppTone.warning,
          ),
        ),
        onTap: () => ReceiptSettingsSheet.show(context, settings),
      ),
    );
  }
}
