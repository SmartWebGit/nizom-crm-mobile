import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/enums/group_status.dart';
import 'package:nizom_crm_mobile/core/enums/group_status_label.dart';
import 'package:nizom_crm_mobile/core/enums/weekday.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A group on its teacher's card: the course (a subject of a cluster says so), the days with the
/// hours and the room, and how many students are in it.
class MentorGroupTile extends StatelessWidget {
  const MentorGroupTile({super.key, required this.group, this.onTap});

  final MentorDashboardGroup group;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lessonDays = Weekday.parseList(group.lessonDays);
    final days = [
      for (final day in Weekday.values)
        if (lessonDays.contains(day)) day.shortLabel(l10n),
    ].join(' · ');
    // A group may have no hours yet.
    final hours = [
      for (final time in [group.startTime, group.endTime])
        if (parseTime(time) != null) formatTime(time),
    ].join('–');
    final schedule = [
      [days, hours].where((part) => part.isNotEmpty).join(', '),
      group.classroomName ?? '',
    ].where((part) => part.isNotEmpty).join(' · ');
    final course = group.courseName.trim();
    final status = group.status;
    return AppTile(
      title: group.groupName,
      subtitle: [
        course.isEmpty ? l10n.groupClusterSubgroup : course,
        if (schedule.isNotEmpty) schedule,
      ].join('\n'),
      subtitleMaxLines: 3,
      onTap: onTap,
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        children: [
          StatusBadge(label: l10n.studentsCount(group.studentCount)),
          // The server sends the ones going on now; another status is worth a word.
          if (status != null && status != GroupStatus.active)
            StatusBadge(label: status.groupLabel(l10n), tone: status.tone),
        ],
      ),
    );
  }
}
