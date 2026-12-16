import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/navigation/app_modules.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/utils/format.dart';
import 'package:nizom_crm_mobile/features/clusters/domain/cluster.dart';
import 'package:nizom_crm_mobile/features/groups/presentation/widgets/group_status_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One cluster of the staff's list: the name, "10 months · 1 200 TJS · 4 subjects" under it and
/// the status. A tap opens the cluster's card.
class ClusterListRow extends StatelessWidget {
  const ClusterListRow({
    super.key,
    required this.cluster,
    this.skeleton = false,
  });

  final Cluster cluster;

  /// The made-up row of the first-load skeleton: opens nothing.
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = context.appColors.soft(AppTone.info);
    return AppTile(
      title: cluster.name,
      subtitle: [
        l10n.clustersMonths(cluster.durationInMonth),
        formatTjs(cluster.price),
        l10n.clustersSubjectsCount(cluster.subjects.length),
      ].join(' · '),
      leading: AppIconSquare(
        icon: LucideIcons.layers,
        background: tone.background,
        foreground: tone.foreground,
        size: AppIconSquareSize.dense,
      ),
      bottom: cluster.status == null
          ? null
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: GroupStatusBadge(status: cluster.status),
            ),
      onTap: skeleton || cluster.id <= 0
          ? null
          : () => context.push(AppRoutes.cluster(cluster.id)),
    );
  }
}
