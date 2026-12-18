import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_catalog_header.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_cohorts_block.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_skeleton.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_more_button.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subjects_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';

/// One cluster's card for the staff: the status and the name, the facts (length, price, subjects),
/// the description, the subject menu and the cluster groups that study by it. "⋯" edits or deletes.
class ClusterScreen extends ConsumerWidget {
  const ClusterScreen({super.key, required this.clusterId});

  final int clusterId;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(clusterCohortsProvider(clusterId));
    final _ = await ref.refresh(clusterDetailProvider(clusterId).future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cluster = ref.watch(clusterDetailProvider(clusterId));
    final loaded = cluster.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        actions: [
          if (loaded != null && ClusterMoreButton.visibleFor(ref))
            ClusterMoreButton(cluster: loaded),
        ],
      ),
      body: AppRefresh(
        onRefresh: () => _refresh(ref),
        child: AsyncValueView(
          value: cluster,
          onRetry: () => ref.invalidate(clusterDetailProvider(clusterId)),
          loading: const ClusterGroupSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ClusterCatalogHeader(cluster: data),
              const SizedBox(height: AppSpacing.s5),
              ClusterSubjectsBlock(cluster: data),
              const SizedBox(height: AppSpacing.s5),
              ClusterCohortsBlock(clusterId: data.id),
            ],
          ),
        ),
      ),
    );
  }
}
