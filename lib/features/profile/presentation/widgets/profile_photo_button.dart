import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/user_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// The photo on the profile card with a small camera on its corner: a tap changes the photo.
class ProfilePhotoButton extends StatelessWidget {
  const ProfilePhotoButton({
    super.key,
    required this.profile,
    required this.onTap,
  });

  final UserProfile profile;

  /// `null`: no camera, no tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final avatar = UserAvatar(
      name: profile.fullName,
      imageUrl: profile.imageUrl,
      radius: AppSizes.avatarHero / 2,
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
              PositionedDirectional(
                end: -AppSpacing.s1h,
                bottom: -AppSpacing.s1h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: AppRadius.smBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s1),
                    child: Icon(
                      LucideIcons.camera,
                      size: 16,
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
