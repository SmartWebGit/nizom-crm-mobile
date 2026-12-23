import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_heading.dart';
import 'package:nizom_crm_mobile/shared/widgets/status_badge.dart';

/// Top of the cluster screen (DESIGN.md, "Кластер"): the "Cluster" badge, the name in 26/800 with
/// the group's picture, if it has one, and "3 groups · 24 students · program" under it.
class ClusterHeader extends StatelessWidget {
  const ClusterHeader({super.key, required this.cluster, this.staff = false});

  final ClusterGroup cluster;

  /// The staff also see the day the payments count from, when it is set.
  final bool staff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final facts = [
      l10n.clusterGroupsCount(cluster.subgroupCount),
      l10n.studentsCount(cluster.studentCount),
      if (cluster.clusterName.isNotEmpty) cluster.clusterName,
    ].join(' · ');
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final billingStart = staff ? cluster.billingStartDate : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusBadge(label: l10n.clusterBadge, tone: AppTone.info),
        const SizedBox(height: AppSpacing.s2),
        CoverHeading(
          imageUrl: cluster.imageUrl,
          icon: LucideIcons.layers,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cluster.name, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.s1),
              Text(facts, style: muted),
              if (billingStart != null)
                Text(
                  l10n.clustersBillingFrom(formatDate(billingStart)),
                  style: muted,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
