import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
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

  static const double _iconTile = 52;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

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

    return AppTile.custom(
      onTap: onTap,
      state: blockOver ? TileState.attention : TileState.normal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: AppRadius.avatarBorder,
                ),
                child: SizedBox.square(
                  dimension: _iconTile,
                  child: Icon(
                    Icons.layers_outlined,
                    size: 26,
                    color: colors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s2h),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cluster.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (line.isNotEmpty)
                      Text(
                        line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                    if (mine.isNotEmpty)
                      Text(
                        l10n.clusterYouTeach(
                          mine.map((subgroup) => subgroup.subject).join(', '),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Wrap(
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
                StatusBadge(
                  label: l10n.clusterBlockOver,
                  tone: AppTone.warning,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
