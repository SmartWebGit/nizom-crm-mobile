import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/groups/domain/group.dart';

/// Top of the group screen (DESIGN.md, "Группа"): the name in 26/800, under it "course · room ·
/// 14 students", and the schedule with the teacher on a second line. The status badge sits in the
/// app bar.
class GroupHeader extends StatelessWidget {
  const GroupHeader({super.key, required this.group});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final course = group.isCluster
        ? l10n.groupClusterSubgroup
        : group.courseName;
    final facts = [
      ?course,
      ?group.classroom?.name,
      l10n.studentsCount(group.currentStudentsCount),
    ].join(' · ');

    final days = [
      for (final day in Weekday.values)
        if (group.lessonDays.contains(day)) day.shortLabel(l10n),
    ].join(', ');
    final schedule = [
      if (days.isNotEmpty) days,
      if (group.lessonStartTime.isNotEmpty) group.timeRange,
      if (group.mentor.fullName.isNotEmpty) group.mentor.fullName,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(group.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.s1),
        Text(facts, style: muted),
        if (schedule.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s1 / 2),
          Text(schedule, style: muted),
        ],
      ],
    );
  }
}
