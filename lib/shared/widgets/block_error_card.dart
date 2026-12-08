import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_sounds.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Compact error card rendered inside a multi-block screen so one failed request does not blank
/// out the rest of the screen.
class BlockErrorCard extends StatelessWidget {
  const BlockErrorCard({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  /// The retry sound, then [onRetry].
  void _retry() {
    AppSounds.retry();
    onRetry?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = message ?? l10n.blockLoadError;

    return AppCard(
      child: Row(
        children: [
          Icon(LucideIcons.circleAlert, color: scheme.error, size: 20),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: AppSpacing.s2),
            AppButton(
              label: l10n.retry,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              expanded: false,
              onPressed: _retry,
            ),
          ],
        ],
      ),
    );
  }
}
