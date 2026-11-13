import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

enum AppButtonVariant { primary, tonal, text, danger }

/// Height and label size: [large] is the main action of a screen (52), [medium] a secondary one
/// (48), [small] a button inside a list row or toolbar (40).
enum AppButtonSize {
  large(AppSizes.buttonLarge, 16, 20),
  medium(AppSizes.buttonMedium, 15, 16),
  small(AppSizes.buttonSmall, 14, 14);

  const AppButtonSize(this.height, this.fontSize, this.horizontalPadding);

  final double height;
  final double fontSize;
  final double horizontalPadding;
}

/// The app's only button. One primary action per screen; pair it with a [AppButtonVariant.tonal]
/// secondary one (Filter / Cancel). [AppButtonVariant.danger] is a solid red button for
/// irreversible actions; "Sign out" is a red *text* button, not this one.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Shows a spinner instead of the label and disables the button (disabled look, no taps).
  final bool loading;
  final IconData? icon;

  /// Full width (default) or as wide as its content.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;

    final (Color background, Color foreground) = switch (variant) {
      AppButtonVariant.primary => (colors.primaryFill, scheme.onPrimary),
      AppButtonVariant.tonal => (colors.primarySoft, colors.primaryText),
      AppButtonVariant.text => (Colors.transparent, colors.primaryText),
      AppButtonVariant.danger => (colors.errorFill, Colors.white),
    };

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Theme.of(context).disabledColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: size == AppButtonSize.small ? 18 : 20),
                const SizedBox(width: AppSpacing.s2),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    // While loading the button is disabled for real: Material gives it the disabled colors.
    final VoidCallback? effectiveOnPressed = loading ? null : onPressed;
    final style = FilledButton.styleFrom(
      minimumSize: Size(expanded ? double.infinity : 0, size.height),
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
      backgroundColor: background,
      foregroundColor: foreground,
      textStyle: TextStyle(
        fontSize: size.fontSize,
        fontWeight: FontWeight.w700,
      ),
    );

    if (variant == AppButtonVariant.text) {
      return TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(expanded ? double.infinity : 0, size.height),
          padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdBorder),
          foregroundColor: foreground,
          textStyle: TextStyle(
            fontSize: size.fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: content,
      );
    }

    return FilledButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: content,
    );
  }
}
