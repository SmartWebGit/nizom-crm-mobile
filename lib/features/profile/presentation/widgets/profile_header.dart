import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// The card of the profile (DESIGN.md, "Профиль"): avatar (a tap changes the photo), name, role
/// and center. A student also gets the study status line.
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

    final role = profile.role;
    final effectiveCenter = (displayCenterName ?? profile.centerName)?.trim();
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
          _PhotoAvatar(profile: profile, onTap: onChangePhoto),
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
                for (final line in [
                  if (role != null) role.label(l10n),
                  if (effectiveCenter != null && effectiveCenter.isNotEmpty)
                    effectiveCenter,
                ]) ...[
                  const SizedBox(height: AppSpacing.s1 / 2),
                  Text(
                    line,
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
        ],
      ),
    );
  }
}

/// The avatar with a small camera on it: the photo changes by tapping it.
class _PhotoAvatar extends StatelessWidget {
  const _PhotoAvatar({required this.profile, required this.onTap});

  final UserProfile profile;

  /// Null while the subscription is suspended: no camera, no tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final avatar = UserAvatar(
      name: profile.fullName,
      imageUrl: profile.imageUrl,
      radius: 28,
    );
    if (onTap == null) return avatar;

    return Tooltip(
      message: context.l10n.profileChangePhoto,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: -AppSpacing.s1,
                bottom: -AppSpacing.s1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s1),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 14,
                      color: colors.primaryText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
