import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/profile/domain/mentor_dashboard.dart';
import 'package:nizom_crm_mobile/features/profile/presentation/widgets/profile_stat_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_popover.dart';

/// A mentor's three numbers side by side: active groups, students, lessons passed, in the three
/// colors of the counters on Today. The server counts students and lessons with the finished groups;
/// lessons have no list of their own, so their tile says in a popover ([lessonsHint]) what is
/// counted.
class MentorStatTiles extends StatelessWidget {
  const MentorStatTiles({
    super.key,
    required this.stats,
    required this.lessonsHint,
    this.onGroups,
    this.onStudents,
  });

  final MentorDashboardStats stats;
  final String lessonsHint;

  /// Where the number leads; `null` — it is only a number here.
  final VoidCallback? onGroups;
  final VoidCallback? onStudents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileStatTile(
            icon: LucideIcons.users,
            face: colors.primaryFill,
            edge: colors.primaryEdge,
            iconColor: colors.onSuccess,
            value: '${stats.activeGroups}',
            label: l10n.profileStatGroups(stats.activeGroups),
            onTap: onGroups,
          ),
          const SizedBox(width: AppSpacing.s2),
          ProfileStatTile(
            icon: LucideIcons.graduationCap,
            face: colors.successFill,
            edge: colors.successEdge,
            iconColor: colors.onSuccess,
            value: '${stats.totalStudents}',
            label: l10n.profileStatStudents(stats.totalStudents),
            onTap: onStudents,
          ),
          const SizedBox(width: AppSpacing.s2),
          // The builder's context is the tile: the popover points at it.
          Builder(
            builder: (tile) => ProfileStatTile(
              icon: LucideIcons.calendarCheck,
              face: colors.warningFill,
              edge: colors.warningEdge,
              iconColor: colors.onWarning,
              value: '${stats.completedLessons}',
              label: l10n.profileStatLessons(stats.completedLessons),
              onTap: () => showAppPopover<void>(
                tile,
                builder: (popover) => Text(
                  lessonsHint,
                  style: Theme.of(popover).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
