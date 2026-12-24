import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_icon_square.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_tile.dart';

/// One number of the profile, centered: a colored icon tile with an edge, the number in 26/800 and
/// its word under it. Three of them stand side by side, so the word always takes two lines and the
/// icons and numbers stay on one level. With [onTap] the tile presses down on its edge.
class ProfileStatTile extends StatelessWidget {
  const ProfileStatTile({
    super.key,
    required this.icon,
    required this.face,
    required this.edge,
    required this.iconColor,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color face;
  final Color edge;
  final Color iconColor;

  /// Already formatted: a count, or a percent.
  final String value;
  final String label;
  final VoidCallback? onTap;

  /// The height of a row of tiles, for its place while the numbers load.
  static const double skeletonHeight = 132;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final word = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: labelStyle,
    );

    return Expanded(
      child: AppTile.custom(
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconSquare(
                icon: icon,
                background: face,
                foreground: iconColor,
                edge: edge,
              ),
              const SizedBox(height: AppSpacing.s2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: theme.textTheme.titleLarge),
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
                  // One long word would break in the middle on a narrow phone: it shrinks.
                  if (label.trim().contains(' '))
                    word
                  else
                    FittedBox(fit: BoxFit.scaleDown, child: word),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
