import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/auth/auth_controller.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/permissions/app_action.dart';
import 'package:nizom_crm_mobile/core/permissions/permissions.dart';
import 'package:nizom_crm_mobile/core/subscription/subscription_provider.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/providers/clusters_providers.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_group_card.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';
import 'package:nizom_crm_mobile/shared/widgets/async_block.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';
import 'package:nizom_crm_mobile/shared/widgets/skeleton_tile_list.dart';

/// "Groups of this cluster" on its card: every cluster group that studies by it, each opening its
/// screen, and "New cluster group" with this cluster already picked.
class ClusterCohortsBlock extends ConsumerWidget {
  const ClusterCohortsBlock({super.key, required this.clusterId});

  final int clusterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mayCreate = can(
      ref.watch(currentRoleProvider),
      AppAction.clusterGroupsCreate,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.clustersCohortsOfCluster),
        const SizedBox(height: AppSpacing.s2),
        AsyncBlock(
          value: ref.watch(clusterCohortsProvider(clusterId)),
          loading: const SkeletonTileList(itemCount: 2, avatar: false),
          onRetry: () => ref.invalidate(clusterCohortsProvider(clusterId)),
          isEmpty: (page) => page.data.isEmpty,
          emptyMessage: l10n.clustersNoCohorts,
          data: (page) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, cohort) in page.data.indexed) ...[
                if (index > 0) const SizedBox(height: AppSpacing.s1h),
                ClusterGroupCard(
                  cluster: cohort,
                  onTap: () => context.push(AppRoutes.cohort(cohort.id)),
                ),
              ],
            ],
          ),
        ),
        if (mayCreate) ...[
          const SizedBox(height: AppSpacing.s3),
          AppButton(
            label: l10n.clustersCohortCreateTitle,
            icon: LucideIcons.plus,
            variant: AppButtonVariant.outline,
            size: AppButtonSize.medium,
            locked: ref.watch(isReadOnlyProvider),
            onPressed: () => context.push(AppRoutes.cohortCreateFor(clusterId)),
          ),
        ],
      ],
    );
  }
}
