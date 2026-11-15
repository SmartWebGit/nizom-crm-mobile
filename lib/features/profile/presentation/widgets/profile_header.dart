import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Top card of the profile screen: avatar, full name, `role · ID`, phone and the photo button.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.profile, this.onChangePhoto});

  final UserProfile profile;

  /// Null disables the camera button (e.g. when the center's subscription is suspended).
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    final role = profile.role;
    final roleAndId = [
      if (role != null) role.label(l10n),
      if (profile.id > 0) l10n.profileId(profile.id),
    ].join(' · ');
    final phone = profile.phoneNumber;
    final subStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return AppCard(
      child: Row(
        children: [
          UserAvatar(
            name: profile.fullName,
            imageUrl: profile.imageUrl,
            radius: 32,
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (roleAndId.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    roleAndId,
                    style: subStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (phone != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    phone,
                    style: subStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Tooltip(
            message: l10n.profileChangePhoto,
            child: Material(
              color: colors.primarySoft,
              borderRadius: AppRadius.mdBorder,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onChangePhoto,
                child: SizedBox(
                  width: AppSizes.buttonMedium,
                  height: AppSizes.buttonMedium,
                  child: Icon(
                    Icons.photo_camera_outlined,
                    color: onChangePhoto == null
                        ? scheme.onSurfaceVariant
                        : colors.primaryText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
