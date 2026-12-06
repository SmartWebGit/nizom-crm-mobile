import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_session.dart';
import 'package:nizom_crm_mobile/core/config/env.dart';
import 'package:nizom_crm_mobile/core/enums/role_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// Top of "Today": avatar, name (18/800) and role, and on the right whatever [trailing] is (the
/// bell), as on the canvas.
class TodayHeader extends StatelessWidget {
  const TodayHeader({super.key, required this.user, this.trailing});

  final AuthUser user;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        UserAvatar(
          name: user.fullName,
          imageUrl: Env.fileUrl(user.picturePath),
          radius: AppSizes.iconButton / 2,
        ),
        const SizedBox(width: AppSpacing.s2h),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              Text(
                user.role.label(context.l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
