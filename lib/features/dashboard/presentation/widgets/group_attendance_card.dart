import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/dashboard/domain/group_attendance.dart';
import 'package:nizom_crm_mobile/features/desk/presentation/widgets/desk_person_row.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// One group's lesson of the day: its time and course, how many came of how many (red when some
/// were absent), late and not yet marked; under it the absent students to ring.
class GroupAttendanceCard extends StatelessWidget {
  const GroupAttendanceCard({super.key, required this.group});

  final GroupAttendance group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      '${group.startTime}–${group.endTime}',
      ?group.courseName,
      if (group.late > 0) l10n.deskLateCount(group.late),
      if (group.unmarked > 0) l10n.dashboardUnmarked(group.unmarked),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTile(
          state: group.absent > 0 ? TileState.attention : TileState.normal,
          title: group.groupName,
          subtitle: details,
          trailing: StatusBadge(
            label: l10n.deskArrivedOf(group.arrived, group.total),
            tone: group.absent > 0 ? AppTone.warning : AppTone.success,
          ),
          showChevron: !group.isCluster && group.groupId > 0,
          onTap: !group.isCluster && group.groupId > 0
              ? () => context.push(AppRoutes.groupJournal(group.groupId))
              : null,
        ),
        for (final student in group.absentStudents) ...[
          const SizedBox(height: AppSpacing.s1),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.s4),
            child: DeskPersonRow(
              id: student.studentId,
              name: student.fullName,
              caption: student.consecutiveAbsentDays > 1
                  ? l10n.dashboardAbsentInARow(student.consecutiveAbsentDays)
                  : l10n.dashboardAbsent,
              phone: student.phoneNumber,
              alert: student.consecutiveAbsentDays >= 3,
              onTap: student.studentId > 0
                  ? () => context.push(AppRoutes.studentCard(student.studentId))
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}
