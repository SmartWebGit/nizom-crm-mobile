import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_profile_detail.dart';
import 'package:nizom_crm_mobile/shared/widgets/initials_avatar.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// The top of the staff's student card: a big avatar, the name and the student's status.
class StaffStudentHeader extends StatelessWidget {
  const StaffStudentHeader({super.key, required this.student});

  final StudentProfileDetail student;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = student.activeStatus;
    return Row(
      children: [
        InitialsAvatar(
          name: student.fullName,
          id: student.id,
          size: AppSizes.avatarLarge,
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.fullName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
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
      ],
    );
  }
}
