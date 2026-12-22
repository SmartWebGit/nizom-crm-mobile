import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/payment_status.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_self_profile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A group of the student: the name with "unpaid", the course, the attendance, the next payment
/// ("Pay by 30 Nov: 400 TJS") and, for a group that was left, the day it was left.
///
/// For the student himself ([forSelf]) every current group opens, a cluster subject too (its row
/// carries the subject's own group); a group he left does not (its journal is closed to him). For
/// staff an ordinary group opens and a cluster subject does not.
class StudentGroupRow extends StatelessWidget {
  const StudentGroupRow({super.key, required this.group, this.forSelf = false});

  final StudentGroupOverviewItem group;
  final bool forSelf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dueDate = group.upcomingDueDate;
    final dueAmount = group.upcomingAmount ?? 0;
    // A due date means "awaiting payment" with no debt (students.md §7): a newly enrolled student
    // also has the pending status then, but owes nothing yet.
    final showDue = dueDate != null && dueAmount > 0;
    final isUnpaid = group.paymentStatus == PaymentStatus.pending && !showDue;
    final canOpen =
        group.groupId > 0 &&
        (forSelf ? group.isActiveMembership : !group.isCluster);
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
      enableFeedback: false,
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
                  if (showDue) ...[
                    const SizedBox(height: AppSpacing.s1h),
                    StatusBadge(
                      label: l10n.studentGroupPaymentDue(
                        formatDayMonthShort(l10n, dueDate),
                        formatTjs(dueAmount),
                      ),
                      tone: StatusTone.warning,
                    ),
                  ],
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
