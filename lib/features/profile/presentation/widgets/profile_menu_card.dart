import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// Account & app action rows inside [ProfileSettingsScreen]:
/// Change email, Change password, Support, About the app (non-tappable, no chevron).
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    super.key,
    this.appVersion = defaultAppVersion,
    this.onChangeEmail,
    this.onChangePassword,
    this.onSupport,
    this.changeEmailEnabled = true,
    this.changePasswordEnabled = true,
  });

  /// Matches `version` in `pubspec.yaml` (`1.0.0+1`).
  static const String defaultAppVersion = '1.0.0';

  final String appVersion;
  final VoidCallback? onChangeEmail;
  final VoidCallback? onChangePassword;
  final VoidCallback? onSupport;
  final bool changeEmailEnabled;
  final bool changePasswordEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final emailSubject = colors.subject(0);
    final supportSubject = colors.subject(2);
    final aboutSubject = colors.subject(1);
    final canEmail = changeEmailEnabled && onChangeEmail != null;
    final canPassword = changePasswordEnabled && onChangePassword != null;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ProfileRowTile(
            leadingIcon: Icons.mail_outline,
            iconBackground: colors.tinted(emailSubject.color),
            iconColor: emailSubject.text,
            title: l10n.profileChangeEmail,
            showChevron: canEmail,
            enabled: canEmail,
            onTap: canEmail ? onChangeEmail : null,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          ProfileRowTile(
            leadingIcon: Icons.vpn_key_outlined,
            iconBackground: colors.primarySoft,
            iconColor: colors.primaryText,
            title: l10n.profileChangePassword,
            showChevron: canPassword,
            enabled: canPassword,
            onTap: canPassword ? onChangePassword : null,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          ProfileRowTile(
            leadingIcon: Icons.headset_mic_outlined,
            iconBackground: colors.tinted(supportSubject.color),
            iconColor: supportSubject.text,
            title: l10n.profileSupport,
            showChevron: onSupport != null,
            onTap: onSupport,
          ),
          const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
          // Debug builds: a long press on the version opens the living UI kit.
          GestureDetector(
            onLongPress: kDebugMode
                ? () => context.push(AppRoutes.uiKit)
                : null,
            child: ProfileRowTile(
              leadingIcon: Icons.info_outline,
              iconBackground: colors.tinted(aboutSubject.color),
              iconColor: aboutSubject.text,
              title: l10n.profileAboutApp,
              trailingText: appVersion,
            ),
          ),
        ],
      ),
    );
  }
}
