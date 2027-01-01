import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button.dart';

/// Label (or spinner) and the optional icon, centered in the face. A label wider than the button
/// (Tajik words are longer, two buttons share a row) gets a little smaller: a cut word on a button
/// leaves the reader guessing what it does.
class AppButtonFace extends StatelessWidget {
  const AppButtonFace({
    super.key,
    required this.button,
    required this.foreground,
    required this.leadingIcon,
  });

  final AppButton button;
  final Color foreground;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final size = button.size;
    final style = switch (size) {
      AppButtonSize.large => textTheme.labelLarge,
      AppButtonSize.medium => textTheme.titleSmall,
      AppButtonSize.small => textTheme.labelMedium,
    }?.copyWith(color: foreground);

    final fade = AppMotion.resolve(context, AppMotion.micro);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The label stays in the tree (invisible) while loading, so the button keeps its width.
          AnimatedOpacity(
            opacity: button.loading ? 0 : 1,
            duration: fade,
            curve: AppMotion.standard,
            alwaysIncludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: size.iconSize, color: foreground),
                  const SizedBox(width: AppSpacing.s2),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(button.label, maxLines: 1, style: style),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: fade,
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exitReverse,
            child: button.loading
                ? SizedBox(
                    key: const ValueKey('loading'),
                    width: size.iconSize,
                    height: size.iconSize,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: foreground,
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('idle')),
          ),
        ],
      ),
    );
  }
}
