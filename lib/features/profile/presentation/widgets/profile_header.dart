import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Compact top card of the profile screen (<= 1/5 screen height):
/// avatar, full name (no duplicate in info block), `Role · Center` (no internal ID), formatted phone,
/// optional single-line student study status (`StatusBadge` only for the `Not studying` exception),
/// and the photo button.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    this.onChangePhoto,
    this.isStudying,
    this.studyingSince,
    this.displayCenterName,
  });

  final UserProfile profile;

  /// Null disables the camera button (e.g. when the center's subscription is suspended).
  final VoidCallback? onChangePhoto;

  /// Student-only: whether the student currently has active groups (`activeGroupsCount > 0`).
  final bool? isStudying;

  /// Student-only: first join date into any group (`summary.studyingSince`).
  final DateTime? studyingSince;

  /// Optional center override (e.g. active center selected by SuperAdmin).
  final String? displayCenterName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    final role = profile.role;
    final effectiveCenter = (displayCenterName ?? profile.centerName)?.trim();
    final roleAndCenter = [
      if (role != null) role.label(l10n),
      if (effectiveCenter != null && effectiveCenter.isNotEmpty)
        effectiveCenter,
    ].join(' · ');

    final phone = formatPhone(profile.phoneNumber);
    final sinceDate = studyingSince;
    final sinceText = sinceDate != null
        ? l10n.studentStudyingSinceShort(formatDate(sinceDate))
        : null;
    final subStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return AppCard(
      child: Row(
        children: [
          UserAvatar(
            name: profile.fullName,
            imageUrl: profile.imageUrl,
            radius: 28,
          ),
          const SizedBox(width: AppSpacing.s3),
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
                if (roleAndCenter.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    roleAndCenter,
                    style: subStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    phone,
                    style: subStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (isStudying != null) ...[
                  const SizedBox(height: AppSpacing.s1),
                  if (isStudying!)
                    Text(
                      sinceDate != null
                          ? l10n.studentStudyingSinceDate(formatDate(sinceDate))
                          : l10n.studentStudyingNow,
                      style: subStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Row(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: StatusBadge(
                            label: l10n.studentNotStudying,
                            tone: StatusTone.neutral,
                          ),
                        ),
                        if (sinceText != null) ...[
                          const SizedBox(width: AppSpacing.s2),
                          Expanded(
                            child: Text(
                              sinceText,
                              style: subStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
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
