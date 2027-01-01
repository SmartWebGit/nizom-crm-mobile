import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_pressable_scale.dart';

/// One option of [AppChoiceChips]: a tactile pill filled when selected, with a smoothly revealing
/// check mark.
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
    final duration = AppMotion.resolve(context, AppMotion.micro);

    final pill = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standard,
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
          AnimatedSize(
            duration: duration,
            curve: AppMotion.standard,
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: AppMotion.popCurve,
              switchOutCurve: AppMotion.exitReverse,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: selected
                  ? Padding(
                      key: const ValueKey('check'),
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.s1,
                      ),
                      child: Icon(
                        LucideIcons.check,
                        size: 18,
                        color: foreground,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('none')),
            ),
          ),
          // A long label on a narrow screen is shortened, it never pushes out of the pill.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: onTap == null ? scheme.onSurfaceVariant : foreground,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: onTap == null
          ? pill
          : AppPressableScale(onTap: onTap, child: pill),
    );
  }
}
