import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/student_study_summary.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover.dart';

/// A student's numbers side by side, like the mentor's: active groups (blue), the attendance
/// (green), the average grade (amber). The last two say in a popover what is counted. A number the
/// student does not have yet (no lessons, no grades) is left out.
class StudentStatTiles extends StatelessWidget {
  const StudentStatTiles({
    super.key,
    required this.summary,
    required this.attendanceHint,
    required this.gradeHint,
    this.onGroups,
  });

  final StudentStudySummary summary;
  final String attendanceHint;
  final String gradeHint;

  /// Where the number of groups leads; `null` — it is only a number here.
  final VoidCallback? onGroups;

  /// The builder's context is the tile: the popover points at it.
  Widget _hinted(String hint, Widget Function(VoidCallback onTap) tile) {
    return Builder(
      builder: (context) => tile(
        () => showAppPopover<void>(
          context,
          builder: (popover) =>
              Text(hint, style: Theme.of(popover).textTheme.bodyMedium),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final grade = summary.averageGrade;
    const gap = SizedBox(width: AppSpacing.s2);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileStatTile(
            icon: LucideIcons.users,
            face: colors.primaryFill,
            edge: colors.primaryEdge,
            iconColor: colors.onSuccess,
            value: '${summary.activeGroupsCount}',
            label: l10n.profileStatGroups(summary.activeGroupsCount),
            onTap: onGroups,
          ),
          if (summary.totalLessons > 0) ...[
            gap,
            _hinted(
              attendanceHint,
              (onTap) => ProfileStatTile(
                icon: LucideIcons.listChecks,
                face: colors.successFill,
                edge: colors.successEdge,
                iconColor: colors.onSuccess,
                value: '${summary.attendanceRatePercent.round()}%',
                label: l10n.studentAttendance,
                onTap: onTap,
              ),
            ),
          ],
          if (grade != null) ...[
            gap,
            _hinted(
              gradeHint,
              (onTap) => ProfileStatTile(
                icon: LucideIcons.star,
                face: colors.warningFill,
                edge: colors.warningEdge,
                iconColor: colors.onWarning,
                value: '${grade.round()}',
                label: l10n.studentAverageGrade,
                onTap: onTap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
