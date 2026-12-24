import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/phone_call_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/user_avatar.dart';

/// The top of a person's card for the staff (a teacher, an employee, a student): the photo (or the
/// initials), the name, the status, an optional line under it (the role) and the phone at hand.
class PersonHeader extends StatelessWidget {
  const PersonHeader({
    super.key,
    required this.id,
    required this.name,
    this.imageUrl,
    this.status,
    this.caption,
    this.phone,
  });

  final int id;
  final String name;
  final String? imageUrl;
  final GroupStatus? status;
  final String? caption;

  /// The number the button at the end rings; without one there is no button.
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = this.status;
    final caption = this.caption;
    return Row(
      children: [
        UserAvatar(
          name: name,
          id: id,
          imageUrl: imageUrl,
          radius: AppSizes.avatarLarge / 2,
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
              if (caption != null) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  caption,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (status != null) ...[
                const SizedBox(height: AppSpacing.s1),
                StatusBadge(
                  label: status.label(context.l10n),
                  tone: status.tone,
                ),
              ],
            ],
          ),
        ),
        if (phone != null) ...[
          const SizedBox(width: AppSpacing.s2),
          PhoneCallButton(phone: phone),
        ],
      ],
    );
  }
}
