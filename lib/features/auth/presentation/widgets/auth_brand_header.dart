import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/auth/presentation/widgets/auth_logo.dart';

/// The Nizom logo and the welcome title (26/800) at the top of the login screen. The logo already
/// says the name, so there is no separate mark (logo or mark, not both).
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AuthLogo(),
        const SizedBox(height: AppSpacing.s4),
        Semantics(
          header: true,
          child: Text(
            context.l10n.authWelcome,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ],
    );
  }
}
