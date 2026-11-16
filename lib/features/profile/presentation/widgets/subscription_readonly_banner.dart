import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Notice shown at the top of profile and settings when the center's subscription is suspended
/// (`isReadOnlyProvider == true`). Uses `surfaceContainer` + 1 px `error` border per DESIGN.md.
class SubscriptionReadOnlyBanner extends StatelessWidget {
  const SubscriptionReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadius.lgBorder,
        border: Border.all(color: scheme.error),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s3),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: scheme.error, size: 20),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Text(
                context.l10n.subscriptionReadOnlyBanner,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
