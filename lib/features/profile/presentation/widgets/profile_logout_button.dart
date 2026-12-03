import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Sign out" at the bottom of the profile (DESIGN.md, "Профиль"): the white danger-outline button
/// of the kit, full width. The caller asks for confirmation.
class ProfileLogoutButton extends StatelessWidget {
  const ProfileLogoutButton({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.logout,
      icon: LucideIcons.logOut,
      variant: AppButtonVariant.dangerOutline,
      size: AppButtonSize.medium,
      onPressed: onLogout,
    );
  }
}
