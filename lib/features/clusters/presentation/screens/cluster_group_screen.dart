import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_facts_card.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_header.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subgroups.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton.dart';

/// The cluster (DESIGN.md, "Кластер"): the back tile and the status badge on top; the name with
/// "groups · students · program"; the card of three facts; the groups of the cluster. Opened inside
/// the shell, under the bottom bar.
class ClusterGroupScreen extends ConsumerWidget {
  const ClusterGroupScreen({super.key, required this.clusterGroupId});

  final int clusterGroupId;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(myGroupIdsProvider);
    final _ = await ref.refresh(
      clusterGroupDetailProvider(clusterGroupId).future,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cluster = ref.watch(clusterGroupDetailProvider(clusterGroupId));
    final myGroupIds = ref.watch(myGroupIdsProvider).valueOrNull;
    final status = cluster.valueOrNull?.status;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        actions: [
          if (status != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppSpacing.screenH,
              ),
              child: Center(child: GroupStatusBadge(status: status)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: AsyncValueView(
          value: cluster,
          onRetry: () =>
              ref.invalidate(clusterGroupDetailProvider(clusterGroupId)),
          loading: const _ClusterSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ClusterHeader(cluster: data),
              const SizedBox(height: AppSpacing.s4),
              ClusterFactsCard(cluster: data, myGroupIds: myGroupIds),
              const SizedBox(height: AppSpacing.s4),
              ClusterSubgroups(
                subgroups: data.subgroups,
                myGroupIds: myGroupIds,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shape of the screen while the cluster loads: the title lines, the facts, the rows.
class _ClusterSkeleton extends StatelessWidget {
  const _ClusterSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: context.screenPadding,
      children: const [
        SkeletonBox(width: 220, height: 30),
        SizedBox(height: AppSpacing.s2),
        SkeletonBox(width: 260, height: 16),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 72, radius: AppRadius.lg),
        SizedBox(height: AppSpacing.s4),
        SkeletonBox(height: 96),
        SizedBox(height: AppSpacing.s1h),
        SkeletonBox(height: 96),
      ],
    );
  }
}
