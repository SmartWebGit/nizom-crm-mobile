import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// One option of [AppChoiceChips]: a pill, filled when selected.
class AppChoicePill extends StatelessWidget {
  const AppChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;

  /// `null` while the whole group is disabled.
  final VoidCallback? onTap;

  static const double _height = 40;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final foreground = selected ? colors.primaryText : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          enableFeedback: false,
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            height: _height,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            decoration: ShapeDecoration(
              color: selected ? colors.primarySoft : Colors.transparent,
              shape: StadiumBorder(
                side: BorderSide(
                  color: selected ? colors.primaryText : colors.inputBorder,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(LucideIcons.check, size: 18, color: foreground),
                  const SizedBox(width: AppSpacing.s1),
                ],
                // A long label on a narrow screen is shortened, it never pushes out of the pill.
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: onTap == null
                          ? scheme.onSurfaceVariant
                          : foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
