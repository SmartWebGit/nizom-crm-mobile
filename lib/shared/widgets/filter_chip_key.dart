import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The key every filter of a list is drawn as (`FilterOptionChip`, `FilterPickedChip`): a name and
/// an icon on an edge, highlighted while the filter is on ([active]).
class FilterChipKey extends StatelessWidget {
  const FilterChipKey({
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final tile = colors.tile(active ? TileState.selected : TileState.normal);
    final foreground = active
        ? colors.primaryText
        : theme.colorScheme.onSurfaceVariant;
    return EdgePressable(
      onTap: onTap,
      face: tile.fill,
      edge: tile.edge,
      border: tile.border,
      selected: active,
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.statusKey),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s1),
              Icon(icon, size: 18, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
