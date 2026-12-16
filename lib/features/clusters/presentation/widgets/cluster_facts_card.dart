import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/utils/date.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_group.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_fact.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_card.dart';

/// The card of three facts on the cluster screen: how many of its groups the mentor teaches, when
/// the cluster group started and when it ends (the header above already counts groups and
/// students). An unknown fact is a dash. The staff see "launched or not" as the first fact.
class ClusterFactsCard extends StatelessWidget {
  const ClusterFactsCard({
    super.key,
    required this.cluster,
    this.myGroupIds,
    this.staff = false,
  });

  final ClusterGroup cluster;

  /// The staff see whether it was launched instead of "mine".
  final bool staff;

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
          if (staff)
            ClusterFact(
              label: l10n.clustersFactLaunch,
              value: cluster.started
                  ? l10n.clustersLaunched
                  : l10n.clustersNotLaunched,
            )
          else
            ClusterFact(
              label: l10n.clusterFactMine,
              value: mine == null ? '—' : '${cluster.subgroupsIn(mine).length}',
            ),
          const SizedBox(width: AppSpacing.s2),
          ClusterFact(
            label: l10n.clusterFactStart,
            value: day(cluster.startDate),
          ),
          const SizedBox(width: AppSpacing.s2),
          ClusterFact(label: l10n.clusterFactEnd, value: day(cluster.endDate)),
        ],
      ),
    );
  }
}
