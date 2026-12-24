import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/roster_payment_badge.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_entry.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_group_marks.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/student_subject_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_thumb.dart';

/// A group of the student: the course and since when (or until when) the student is in it, the
/// payment mark with the next sum ("Pay by 30 Nov: 400 TJS"), the attendance and the points. A
/// cluster's group is one row: its payment once, then every subject with its own marks.
///
/// A tap opens the group, or the cluster's group as a whole.
class StudentGroupRow extends StatelessWidget {
  const StudentGroupRow({super.key, required this.entry});

  final StudentGroupEntry entry;

  String? get _location {
    final group = entry.main;
    // The router sends the staff on to their own page of the cluster's group.
    if (entry.isCluster) return AppRoutes.clusterGroup(group.clusterGroupId!);
    return group.groupId > 0 ? '${AppRoutes.groups}/${group.groupId}' : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = entry.main;
    final joined = group.joinDate;
    final paysFrom = group.billingFromDate;
    final left = group.isActiveMembership ? null : group.leaveDate;
    final mark = group.paymentMark;
    final course = group.courseName.trim();
    final marks = !entry.isCluster && group.hasMarks;
    final location = _location;

    final subtitle = [
      if (course.isNotEmpty) course,
      if (left != null)
        l10n.groupInGroupUntil(formatDate(left))
      else if (joined != null)
        l10n.groupInGroupSince(formatDate(joined)),
      // Most pay from the day they came; another day is worth a word.
      if (left == null &&
          paysFrom != null &&
          formatDate(paysFrom) != formatDate(joined))
        l10n.groupBillingStartsOn(formatDate(paysFrom)),
    ].join('\n');

    return AppTile(
      title: entry.isCluster
          ? group.clusterGroupName ?? course
          : group.groupName,
      titleMaxLines: 2,
      subtitle: subtitle.isEmpty ? null : subtitle,
      subtitleMaxLines: 4,
      leading: CoverThumb(
        imageUrl: entry.isCluster ? group.courseImageUrl : group.groupImageUrl,
        icon: entry.isCluster ? LucideIcons.layers : LucideIcons.users,
      ),
      onTap: location == null ? null : () => context.push(location),
      bottom: mark == null && !marks && !entry.isCluster
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s1h,
              children: [
                if (mark != null || marks)
                  Wrap(
                    spacing: AppSpacing.s2,
                    runSpacing: AppSpacing.s1h,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (mark != null)
                        RosterPaymentBadge(
                          state: mark,
                          dueDate: group.upcomingDueDate,
                          amount: group.upcomingAmount,
                        ),
                      if (marks) StudentGroupMarks(group: group),
                    ],
                  ),
                if (entry.isCluster)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(
                          color: context.appColors.border,
                          width: AppSizes.border,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.s2h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final subject in entry.rows)
                            StudentSubjectRow(subject: subject),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
