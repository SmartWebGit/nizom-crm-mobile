import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// One number of the profile, centered: a colored icon tile with an edge, the number in 26/800 and
/// its word under it. Three of them stand side by side, so the word always takes two lines and the
/// icons and numbers stay on one level.
class ProfileStatTile extends StatelessWidget {
  const ProfileStatTile({
    super.key,
    required this.icon,
    required this.face,
    required this.edge,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color face;
  final Color edge;
  final Color iconColor;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Expanded(
      child: AppTile.custom(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EdgePressable(
                onTap: null,
                face: face,
                edge: edge,
                borderRadius: AppRadius.avatarBorder,
                semanticsButton: false,
                child: SizedBox.square(
                  dimension: AppSizes.avatar,
                  child: Icon(icon, size: 20, color: iconColor),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$value', style: theme.textTheme.titleLarge),
              ),
              Stack(
                alignment: Alignment.topCenter,
                children: [
                  // Holds the height of two lines, whatever the word.
                  ExcludeSemantics(
                    child: Opacity(
                      opacity: 0,
                      child: Text('\n', maxLines: 2, style: labelStyle),
                    ),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
