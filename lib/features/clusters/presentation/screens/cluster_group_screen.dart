import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/core/theme/screen_insets.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/cluster_staff.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cluster_group_detail_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/cohort_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/my_group_ids_provider.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_facts_card.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_skeleton.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_header.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subgroups.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_add_subgroup_button.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_more_button.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cohort_students_block.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/subgroup_staff_menu.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_back_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_refresh.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_value_view.dart';

/// The cluster (DESIGN.md, "Кластер"): the back tile and the status badge on top; the name with
/// "groups · students · program"; the card of three facts; the groups of the cluster. Opened inside
/// the shell, under the bottom bar.
///
/// The staff (Admin, Manager) get the same screen with their tools: "⋯" (edit, launch, delete), a
/// menu on each subgroup, "Add subgroup" and the students of the cluster group.
class ClusterGroupScreen extends ConsumerWidget {
  const ClusterGroupScreen({super.key, required this.clusterGroupId});

  final int clusterGroupId;

  Future<void> _refresh(WidgetRef ref, {required bool staff}) async {
    if (staff) {
      ref
        ..invalidate(cohortStudentsProvider(clusterGroupId))
        ..invalidate(cohortLeftStudentsProvider(clusterGroupId));
    } else {
      ref.invalidate(myGroupIdsProvider);
    }
    final _ = await ref.refresh(
      clusterGroupDetailProvider(clusterGroupId).future,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = isClusterStaff(ref.watch(currentRoleProvider));
    final cluster = ref.watch(clusterGroupDetailProvider(clusterGroupId));
    final myGroupIds = staff ? null : ref.watch(myGroupIdsProvider).value;
    final data = cluster.value;
    final status = data?.status;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        leadingWidth: AppBackButton.width,
        actions: [
          if (status != null)
            Padding(
              padding: EdgeInsetsDirectional.only(
                end: staff && data != null ? AppSpacing.s2 : AppSpacing.screenH,
              ),
              child: Center(child: GroupStatusBadge(status: status)),
            ),
          if (staff && data != null) CohortMoreButton(cohort: data),
        ],
      ),
      body: AppRefresh(
        onRefresh: () => _refresh(ref, staff: staff),
        child: AsyncValueView(
          value: cluster,
          onRetry: () =>
              ref.invalidate(clusterGroupDetailProvider(clusterGroupId)),
          loading: const ClusterGroupSkeleton(),
          data: (data) => ListView(
            padding: context.screenPadding,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              ClusterHeader(cluster: data, staff: staff),
              const SizedBox(height: AppSpacing.s4),
              ClusterFactsCard(
                cluster: data,
                myGroupIds: myGroupIds,
                staff: staff,
              ),
              const SizedBox(height: AppSpacing.s4),
              ClusterSubgroups(
                subgroups: data.subgroups,
                myGroupIds: myGroupIds,
                onStaffTap: staff
                    ? (anchor, subgroup) => SubgroupStaffMenu.open(
                        anchor,
                        ref,
                        cohortId: data.id,
                        subgroup: subgroup,
                      )
                    : null,
                footer: staff ? CohortAddSubgroupButton(cohort: data) : null,
              ),
              if (staff) ...[
                const SizedBox(height: AppSpacing.s5),
                CohortStudentsBlock(cohort: data),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
