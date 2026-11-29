import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// A cluster group in the list: an icon tile, the name, "program · dates", the subjects the mentor
/// teaches in it and badges (students, groups, "block expired" of an own subject). The whole card
/// opens the cluster.
class ClusterGroupCard extends StatelessWidget {
  const ClusterGroupCard({
    super.key,
    required this.cluster,
    required this.onTap,
    this.myGroupIds,
  });

  final ClusterGroup cluster;
  final VoidCallback onTap;

  /// The groups the mentor teaches; `null`: not known (yet).
  final Set<int>? myGroupIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    final mine = cluster.subgroupsIn(myGroupIds ?? const {});
    final blockOver = mine.any((subgroup) => subgroup.blockOver);
    final dates = [
      for (final date in [cluster.startDate, cluster.endDate])
        if (date != null) formatDayMonthShort(l10n, date),
    ].join(' — ');
    final line = [
      if (cluster.clusterName.isNotEmpty) cluster.clusterName,
      if (dates.isNotEmpty) dates,
    ].join(' · ');

    final subtitle = [
      if (line.isNotEmpty) line,
      if (mine.isNotEmpty)
        l10n.clusterYouTeach(
          mine.map((subgroup) => subgroup.subject).join(', '),
        ),
    ].join('\n');

    return AppTile(
      onTap: onTap,
      state: blockOver ? TileState.attention : TileState.normal,
      leading: AppIconSquare(
        icon: Icons.layers_outlined,
        background: colors.primarySoft,
        foreground: colors.primaryText,
        size: AppIconSquareSize.card,
      ),
      title: cluster.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      // The program with dates may take two lines, "You teach" one or two more.
      subtitleMaxLines: 4,
      showChevron: true,
      bottom: Wrap(
        spacing: AppSpacing.s1h,
        runSpacing: AppSpacing.s1h,
        children: [
          StatusBadge(
            label: l10n.studentsCount(cluster.studentCount),
            tone: AppTone.neutral,
          ),
          StatusBadge(
            label: l10n.clusterGroupsCount(cluster.subgroupCount),
            tone: AppTone.neutral,
          ),
          if (blockOver)
            StatusBadge(label: l10n.clusterBlockOver, tone: AppTone.warning),
        ],
      ),
    );
  }
}
