import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// "Выйти" at the bottom of the settings (DESIGN.md, "Профиль"): the white danger-outline button
/// of the kit, full width. The caller asks for confirmation.
class ProfileLogoutCard extends StatelessWidget {
  const ProfileLogoutCard({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: context.l10n.logout,
      icon: Icons.logout_rounded,
      variant: AppButtonVariant.dangerOutline,
      size: AppButtonSize.medium,
      onPressed: onLogout,
    );
  }
}
