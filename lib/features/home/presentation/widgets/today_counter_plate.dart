import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One counter plate of "Today": icon tile on top (beside a bold [value] when given) and a
/// full-width label below so numbers never clip and sibling plates match height inside
/// `IntrinsicHeight`. With [onTap] it presses down on its edge; without it, it is read-only.
class TodayCounterPlate extends StatelessWidget {
  const TodayCounterPlate({
    super.key,
    required this.icon,
    required this.iconFace,
    required this.iconEdge,
    required this.iconColor,
    required this.label,
    this.value,
    this.state = TileState.normal,
    this.onTap,
  });

  final IconData icon;
  final Color iconFace;
  final Color iconEdge;
  final Color iconColor;

  /// Optional prominent number shown beside the icon so it never truncates on narrow screens.
  final String? value;
  final String label;
  final TileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tile = context.appColors.tile(state);
    final figure = value;

    return EdgePressable(
      onTap: onTap,
      face: tile.fill,
      edge: tile.edge,
      border: tile.border,
      semanticsButton: onTap != null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppIconSquare(
                  icon: icon,
                  background: iconFace,
                  foreground: iconColor,
                  edge: iconEdge,
                  size: AppIconSquareSize.small,
                ),
                if (figure != null) ...[
                  const SizedBox(width: AppSpacing.s1h),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        figure,
                        maxLines: 1,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s1h),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: figure == null ? FontWeight.w700 : FontWeight.w600,
                color: figure == null
                    ? null
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
