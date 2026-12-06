import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A group of the student: the name with "unpaid", the course, the attendance and, for a group
/// that was left, the day it was left. An ordinary group opens; a cluster subgroup does not.
class StudentGroupRow extends StatelessWidget {
  const StudentGroupRow({super.key, required this.group});

  final StudentGroupOverviewItem group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUnpaid = group.paymentStatus == PaymentStatus.pending;
    final canOpen = !group.isCluster && group.groupId > 0;
    final courseName = group.courseName.trim();
    final clusterName = group.clusterGroupName?.trim() ?? '';
    final attendanceText =
        '${l10n.studentAttendance}: ${group.attendanceRatePercent.round()}%';
    final subtitle = [
      if (courseName.isNotEmpty) courseName,
      if (group.isCluster && clusterName.isNotEmpty) clusterName,
      attendanceText,
      if (!group.isActiveMembership && group.leaveDate != null)
        formatDate(group.leaveDate),
    ].join(' · ');

    return InkWell(
      borderRadius: AppRadius.smBorder,
      onTap: canOpen
          ? () => context.push('${AppRoutes.groups}/${group.groupId}')
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.groupName,
                          style: theme.textTheme.titleSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isUnpaid) ...[
                        const SizedBox(width: AppSpacing.s2),
                        StatusBadge(
                          label: l10n.studentUnpaid,
                          tone: StatusTone.error,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (canOpen) ...[
              const SizedBox(width: AppSpacing.s2),
              Icon(LucideIcons.chevronRight, color: scheme.onSurfaceVariant),
            ],
          ],
        ),
      ),
    );
  }
}
