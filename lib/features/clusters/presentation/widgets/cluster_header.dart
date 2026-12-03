import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Top of the cluster screen (DESIGN.md, "Кластер"): the "Cluster" badge, the name in 26/800 and
/// "3 groups · 24 students · program" under it.
class ClusterHeader extends StatelessWidget {
  const ClusterHeader({super.key, required this.cluster});

  final ClusterGroup cluster;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final facts = [
      l10n.clusterGroupsCount(cluster.subgroupCount),
      l10n.studentsCount(cluster.studentCount),
      if (cluster.clusterName.isNotEmpty) cluster.clusterName,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusBadge(label: l10n.clusterBadge, tone: AppTone.info),
        const SizedBox(height: AppSpacing.s2),
        Text(cluster.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.s1),
        Text(
          facts,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
