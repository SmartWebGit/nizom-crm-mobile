import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_group_overview_item.dart';

/// How the student does in one group: the attendance and the points a month brings on average.
/// Nothing before the first marked lesson.
class StudentGroupMarks extends StatelessWidget {
  const StudentGroupMarks({super.key, required this.group});

  final StudentGroupOverviewItem group;

  @override
  Widget build(BuildContext context) {
    if (!group.hasMarks) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Text(
      [
        l10n.groupsAttendanceChip(group.attendanceRatePercent.round()),
        l10n.studentPointsPerMonth(group.averageScore.round()),
      ].join(' · '),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
