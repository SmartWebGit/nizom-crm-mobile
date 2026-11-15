import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Bottom card of the profile screen: a red-text "Logout" row with a soft red icon tile.
class ProfileLogoutCard extends StatelessWidget {
  const ProfileLogoutCard({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    return AppCard(
      padding: EdgeInsets.zero,
      child: ProfileRowTile(
        leadingIcon: Icons.logout,
        iconBackground: colors.tinted(scheme.error),
        iconColor: colors.errorText,
        title: l10n.logout,
        titleColor: colors.errorText,
        onTap: onLogout,
      ),
    );
  }
}
