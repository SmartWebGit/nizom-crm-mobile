import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster_subgroup.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/subgroup_owner.dart';
import 'package:nizom_crm_mobile/features/clusters/presentation/widgets/cluster_subgroup_tile_body.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/dashed_border.dart';

/// One group of the cluster (DESIGN.md, "Кластер"): an own one is the "selected" row with the
/// "Mine" badge and a chevron, somebody else's is a muted dashed row with a lock. One that was
/// never activated has no journal: a tap says so instead of opening it. For the staff a tap opens
/// their menu of the subgroup ([onStaffTap]).
class ClusterSubgroupTile extends StatelessWidget {
  const ClusterSubgroupTile({
    super.key,
    required this.subgroup,
    required this.owner,
    required this.onOpen,
    this.onStaffTap,
  });

  final ClusterSubgroup subgroup;
  final SubgroupOwner owner;
  final VoidCallback onOpen;

  /// The staff's menu of the subgroup: a tap opens it instead, also on one not activated.
  final VoidCallback? onStaffTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    if (owner == SubgroupOwner.other) {
      return DashedBorder(
        color: scheme.outlineVariant,
        radius: AppRadius.md,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2h,
          ),
          child: ClusterSubgroupTileBody(
            subgroup: subgroup,
            owner: owner,
            trailing: Icon(
              LucideIcons.lock,
              size: 20,
              color: scheme.onSurfaceVariant,
              semanticLabel: l10n.clusterLocked,
            ),
          ),
        ),
      );
    }

    final staffTap = onStaffTap;
    if (staffTap != null) {
      return AppTile.custom(
        onTap: staffTap,
        child: ClusterSubgroupTileBody(
          subgroup: subgroup,
          owner: owner,
          trailing: Icon(
            LucideIcons.ellipsisVertical,
            color: scheme.onSurfaceVariant,
            size: 22,
          ),
        ),
      );
    }

    return AppTile.custom(
      state: owner == SubgroupOwner.mine && !subgroup.notActivated
          ? TileState.selected
          : TileState.normal,
      onTap: subgroup.notActivated
          ? () =>
                ScaffoldMessenger.of(context).showInfo(l10n.clusterNotActivated)
          : onOpen,
      child: ClusterSubgroupTileBody(
        subgroup: subgroup,
        owner: owner,
        trailing: subgroup.notActivated
            ? null
            : Icon(
                LucideIcons.chevronRight,
                color: scheme.onSurfaceVariant,
                size: 22,
              ),
      ),
    );
  }
}
