import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Four-row list card on the profile screen: Change password, Center, Support, About the app.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    super.key,
    this.centerName,
    this.appVersion = defaultAppVersion,
    this.onChangePassword,
    this.onSupport,
    this.changePasswordEnabled = true,
  });

  /// Matches `version` in `pubspec.yaml` (`1.0.0+1`).
  static const String defaultAppVersion = '1.0.0';

  final String? centerName;
  final String appVersion;
  final VoidCallback? onChangePassword;
  final VoidCallback? onSupport;
  final bool changePasswordEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final centerSubject = colors.subject(3);
    final supportSubject = colors.subject(2);
    final aboutSubject = colors.subject(1);
    final trimmedCenter = centerName?.trim() ?? '';

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ProfileRowTile(
            leadingIcon: Icons.vpn_key_outlined,
            iconBackground: colors.primarySoft,
            iconColor: colors.primaryText,
            title: l10n.profileChangePassword,
            showChevron: true,
            enabled: changePasswordEnabled,
            onTap: onChangePassword,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          ProfileRowTile(
            leadingIcon: Icons.business_outlined,
            iconBackground: colors.tinted(centerSubject.color),
            iconColor: centerSubject.text,
            title: l10n.fieldCenter,
            trailingText: trimmedCenter.isEmpty ? '—' : trimmedCenter,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          ProfileRowTile(
            leadingIcon: Icons.headset_mic_outlined,
            iconBackground: colors.tinted(supportSubject.color),
            iconColor: supportSubject.text,
            title: l10n.profileSupport,
            showChevron: true,
            onTap: onSupport,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          ProfileRowTile(
            leadingIcon: Icons.info_outline,
            iconBackground: colors.tinted(aboutSubject.color),
            iconColor: aboutSubject.text,
            title: l10n.profileAboutApp,
            trailingText: appVersion,
          ),
        ],
      ),
    );
  }
}
