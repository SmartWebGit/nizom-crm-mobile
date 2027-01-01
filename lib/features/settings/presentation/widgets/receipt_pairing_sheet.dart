import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/network/api_exception_l10n.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/settings/domain/receipt_agent.dart';
import 'package:nizom_crm_mobile/features/settings/presentation/providers/settings_providers.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_sheet_frame.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/block_error_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_box.dart';

/// "Connect a printer": a one-time six-digit code to type in the printing app on the computer.
/// The printers' list reloads when the sheet closes.
class ReceiptPairingSheet extends ConsumerStatefulWidget {
  const ReceiptPairingSheet({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) async {
    await showAppSheet<void>(
      context,
      builder: (_) => const ReceiptPairingSheet(),
    );
    if (context.mounted) ref.invalidate(receiptAgentsProvider);
  }

  @override
  ConsumerState<ReceiptPairingSheet> createState() =>
      _ReceiptPairingSheetState();
}

class _ReceiptPairingSheetState extends ConsumerState<ReceiptPairingSheet> {
  late Future<ReceiptPairingCode> _code = _ask();

  Future<ReceiptPairingCode> _ask() =>
      ref.read(settingsActionsProvider).pairingCode();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppSheetFrame(
      title: l10n.settingsPrinterCodeTitle,
      footer: AppButton(
        label: l10n.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: FutureBuilder<ReceiptPairingCode>(
        future: _code,
        builder: (context, snapshot) {
          final code = snapshot.data;
          if (snapshot.hasError) {
            return BlockErrorCard(
              message: errorMessage(l10n, snapshot.error!),
              onRetry: () => setState(() => _code = _ask()),
            );
          }
          if (code == null) return const SkeletonBox(height: 120);
          final expires = code.expiresAt;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(LucideIcons.printer, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.s2),
              SelectableText(
                code.code,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              if (expires != null)
                Text(
                  l10n.settingsPrinterCodeExpires(formatDateTime(expires)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              const SizedBox(height: AppSpacing.s3),
              AppButton(
                label: l10n.settingsPrinterCopyCode,
                icon: LucideIcons.copy,
                variant: AppButtonVariant.outline,
                size: AppButtonSize.small,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code.code));
                  ScaffoldMessenger.of(context)
                      .showSuccess(l10n.settingsPrinterCodeCopied);
                },
              ),
              const SizedBox(height: AppSpacing.s3),
              Text(
                l10n.settingsPrinterCodeHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
