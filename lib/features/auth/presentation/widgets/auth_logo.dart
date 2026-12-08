import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/auth_layout.dart';

/// The Nizom wordmark at the top of the screens before sign-in, the same width as the last frame of
/// the splash. Transparent in both themes, so it sits right on the screen surface.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/nizom_logo.png',
      width: AuthLayout.logoWidth,
      fit: BoxFit.contain,
      semanticLabel: context.l10n.appName,
    );
  }
}
