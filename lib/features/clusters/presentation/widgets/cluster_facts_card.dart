import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The card of three facts on the cluster screen: how many of its groups the mentor teaches, when
/// the cluster group started and when it ends (the header above already counts groups and
/// students). An unknown fact is a dash.
class ClusterFactsCard extends StatelessWidget {
  const ClusterFactsCard({super.key, required this.cluster, this.myGroupIds});

  final ClusterGroup cluster;

  /// The groups the mentor teaches; `null`: not known (yet).
  final Set<int>? myGroupIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = myGroupIds;

    String day(DateTime? date) =>
        date == null ? '—' : formatDayMonthShort(l10n, date);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Fact(
            label: l10n.clusterFactMine,
            value: mine == null ? '—' : '${cluster.subgroupsIn(mine).length}',
          ),
          const SizedBox(width: AppSpacing.s2),
          _Fact(label: l10n.clusterFactStart, value: day(cluster.startDate)),
          const SizedBox(width: AppSpacing.s2),
          _Fact(label: l10n.clusterFactEnd, value: day(cluster.endDate)),
        ],
      ),
    );
  }
}

/// A caption over its value.
class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
