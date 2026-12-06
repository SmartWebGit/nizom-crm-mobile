import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';

/// The Nizom logo and the welcome line at the top of the login screen. The logo already says the
/// name, so there is no separate title (and no separate mark: logo or mark, not both).
///
/// The logo has a transparent background in both light and dark themes so it sits directly on the
/// screen surface without an extra tile.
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
