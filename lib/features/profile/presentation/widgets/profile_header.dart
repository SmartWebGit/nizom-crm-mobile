import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final role = profile.role;
    return Column(
      children: [
        UserAvatar(
          name: profile.fullName,
          imageUrl: profile.imageUrl,
          radius: 44,
        ),
        const SizedBox(height: AppSpacing.s3),
        Text(
          profile.fullName,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (role != null) ...[
          const SizedBox(height: AppSpacing.s2),
          StatusBadge(label: role.label(context.l10n), tone: StatusTone.info),
        ],
      ],
    );
  }
}
