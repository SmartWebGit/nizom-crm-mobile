import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_owner.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subgroup_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/empty_state.dart';
import 'package:nizom_crm_mobile/shared/widgets/section_divider.dart';

/// "Groups of the cluster": the rows, own ones first, and a small note about the locks when there
/// are any. An own group opens the ordinary group screen.
class ClusterSubgroups extends StatelessWidget {
  const ClusterSubgroups({
    super.key,
    required this.subgroups,
    this.myGroupIds,
    this.onStaffTap,
    this.footer,
  });

  final List<ClusterSubgroup> subgroups;

  /// The staff's menu of a subgroup, hung from the row ([anchor]); `null` for the mentor.
  final void Function(BuildContext anchor, ClusterSubgroup subgroup)?
  onStaffTap;

  /// Under the rows: the staff's "Add subgroup".
  final Widget? footer;

  /// The groups the mentor teaches; `null`: not known (yet).
  final Set<int>? myGroupIds;

  SubgroupOwner _owner(ClusterSubgroup subgroup) {
    final mine = myGroupIds;
    if (mine == null) return SubgroupOwner.unknown;
    return mine.contains(subgroup.groupId)
        ? SubgroupOwner.mine
        : SubgroupOwner.other;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final others = [
      for (final subgroup in subgroups)
        if (_owner(subgroup) == SubgroupOwner.other) subgroup,
    ];
    final ordered = [
      for (final subgroup in subgroups)
        if (!others.contains(subgroup)) subgroup,
      ...others,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionDivider(label: l10n.clusterSubgroupsTitle),
        const SizedBox(height: AppSpacing.s2),
        if (ordered.isEmpty) EmptyState(message: l10n.clusterNoSubgroups),
        for (final (index, subgroup) in ordered.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.s1h),
          Builder(
            builder: (anchor) => ClusterSubgroupTile(
              subgroup: subgroup,
              owner: _owner(subgroup),
              onOpen: () =>
                  context.push('${AppRoutes.groups}/${subgroup.groupId}'),
              onStaffTap: switch (onStaffTap) {
                final tap? => () => tap(anchor, subgroup),
                null => null,
              },
            ),
          ),
        ],
        if (footer case final footer?) ...[
          const SizedBox(height: AppSpacing.s3),
          footer,
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s3),
          Text(
            l10n.clusterLockedNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
