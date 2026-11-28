import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_row_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The action list of the profile (DESIGN.md, "Профиль"). A row appears only for the role that
/// gets its callback; password and email stay visible but inactive while the subscription is
/// suspended.
class ProfileMenuCard extends StatelessWidget {
  const ProfileMenuCard({
    super.key,
    required this.onSupport,
    this.onChangePassword,
    this.onChangeEmail,
    this.onPersonalInfo,
    this.onCabinet,
    this.onSchedule,
    this.centerName,
    this.onCenter,
  });

  final VoidCallback? onChangePassword;
  final VoidCallback? onChangeEmail;

  /// Everyone but a student, whose details are in the cabinet.
  final VoidCallback? onPersonalInfo;

  /// Student only.
  final VoidCallback? onCabinet;

  /// Mentor only.
  final VoidCallback? onSchedule;

  /// SuperAdmin only: the picked center and the way to pick another.
  final String? centerName;
  final VoidCallback? onCenter;

  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final accent = SubjectColor(
      color: colors.primaryFill,
      text: colors.primaryText,
    );
    final blue = colors.subject(0);
    final violet = colors.subject(1);
    final teal = colors.subject(2);
    final slate = colors.subject(3);

    final rows = <Widget>[
      ProfileRowTile(
        icon: Icons.vpn_key_outlined,
        tone: accent,
        title: l10n.profileChangePassword,
        onTap: onChangePassword,
      ),
      ProfileRowTile(
        icon: Icons.mail_outline,
        tone: blue,
        title: l10n.profileChangeEmail,
        onTap: onChangeEmail,
      ),
      if (onPersonalInfo != null)
        ProfileRowTile(
          icon: Icons.person_outline,
          tone: violet,
          title: l10n.profilePersonalInfoTitle,
          onTap: onPersonalInfo,
        ),
      if (onCabinet != null)
        ProfileRowTile(
          icon: Icons.school_outlined,
          tone: violet,
          title: l10n.profileCabinet,
          onTap: onCabinet,
        ),
      if (onSchedule != null)
        ProfileRowTile(
          icon: Icons.date_range_outlined,
          tone: teal,
          title: l10n.mentorWeeklySchedule,
          onTap: onSchedule,
        ),
      if (onCenter != null)
        ProfileRowTile(
          icon: Icons.business_outlined,
          tone: slate,
          title: l10n.fieldCenter,
          trailingText: centerName,
          onTap: onCenter,
        ),
      ProfileRowTile(
        icon: Icons.headset_mic_outlined,
        tone: teal,
        title: l10n.profileSupport,
        onTap: onSupport,
      ),
    ];

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              const Divider(indent: ProfileRowTile.dividerIndent, height: 1),
            row,
          ],
        ],
      ),
    );
  }
}
