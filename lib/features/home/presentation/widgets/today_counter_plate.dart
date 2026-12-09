import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One counter plate of "Today": an icon tile and a label, in the row state that fits the number.
/// With [onTap] it presses down on its edge like a row; without it the plate is only read.
class TodayCounterPlate extends StatelessWidget {
  const TodayCounterPlate({
    super.key,
    required this.icon,
    required this.iconFace,
    required this.iconEdge,
    required this.iconColor,
    required this.label,
    this.state = TileState.normal,
    this.onTap,
  });

  final IconData icon;
  final Color iconFace;
  final Color iconEdge;
  final Color iconColor;
  final String label;
  final TileState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = context.appColors.tile(state);
    return EdgePressable(
      onTap: onTap,
      face: tile.fill,
      edge: tile.edge,
      border: tile.border,
      semanticsButton: onTap != null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Row(
          children: [
            AppIconSquare(
              icon: icon,
              background: iconFace,
              foreground: iconColor,
              edge: iconEdge,
              size: AppIconSquareSize.small,
            ),
            const SizedBox(width: AppSpacing.s1h),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
