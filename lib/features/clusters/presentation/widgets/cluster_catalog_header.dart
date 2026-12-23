import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_fact.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/cover_heading.dart';

/// Top of a cluster's card: the status, the name, the card of three facts (length, monthly price,
/// subjects in the menu) and the description, if any.
class ClusterCatalogHeader extends StatelessWidget {
  const ClusterCatalogHeader({super.key, required this.cluster});

  final Cluster cluster;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final description = cluster.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GroupStatusBadge(status: cluster.status),
        ),
        const SizedBox(height: AppSpacing.s2),
        CoverHeading(
          imageUrl: cluster.imageUrl,
          icon: LucideIcons.layers,
          child: Text(cluster.name, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.s4),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClusterFact(
                label: l10n.clustersFactDuration,
                value: l10n.clustersMonths(cluster.durationInMonth),
              ),
              const SizedBox(width: AppSpacing.s2),
              ClusterFact(
                label: l10n.clustersFactPrice,
                value: formatTjs(cluster.price),
              ),
              const SizedBox(width: AppSpacing.s2),
              ClusterFact(
                label: l10n.clustersFactSubjects,
                value: '${cluster.subjects.length}',
              ),
            ],
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.s3),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
