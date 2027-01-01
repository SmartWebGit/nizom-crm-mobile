import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// Tactile card shown by [OfflineGate] while the phone has no internet connection.
class OfflineBlockingDialog extends StatelessWidget {
  const OfflineBlockingDialog({
    super.key,
    required this.isChecking,
    required this.onRetry,
  });

  final bool isChecking;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4h,
        vertical: AppSpacing.s5,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        // Scrolls on a short screen (landscape, big text) instead of overflowing.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EdgePressable(
                onTap: null,
                face: colors.warningFill,
                edge: colors.warningEdge,
                borderRadius: AppRadius.lgBorder,
                edgeHeight: AppSizes.edge,
                semanticsButton: false,
                child: SizedBox.square(
                  dimension: AppSizes.iconSquareCard,
                  child: Icon(
                    LucideIcons.wifiOff,
                    color: colors.onWarning,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  l10n.offlineModalTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s1h),
              Text(
                l10n.offlineModalBody,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppButton(
                label: l10n.offlineModalRetry,
                icon: LucideIcons.refreshCw,
                size: AppButtonSize.medium,
                loading: isChecking,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
