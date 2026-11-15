import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';

/// The Nizom logo and the welcome line at the top of the login screen. The logo already says the
/// name, so there is no separate title (and no separate mark: logo or mark, not both).
///
/// On the light background the logo stands on its own. Its letters are navy and would sink into a
/// dark surface (the same reason `BrandMark` has a tile), so in the dark theme it keeps a white
/// tile.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final logo = Image.asset(
      'assets/brand/nizom_logo.png',
      width: AuthLayout.logoWidth,
      fit: BoxFit.contain,
      semanticLabel: l10n.appName,
    );

    return Column(
      children: [
        if (theme.brightness == Brightness.dark)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadius.lgBorder,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s5,
                vertical: AppSpacing.s4,
              ),
              child: logo,
            ),
          )
        else
          logo,
        const SizedBox(height: AppSpacing.s3),
        Text(
          l10n.authWelcome,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
