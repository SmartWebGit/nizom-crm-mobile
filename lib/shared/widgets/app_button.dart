import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

enum AppButtonVariant { primary, tonal, text }

/// The app's only button. One primary action per screen; pair it with a [AppButtonVariant.tonal]
/// secondary one (Filter / Cancel), as in the reference kit.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Shows a spinner instead of the label and ignores taps; the button keeps its enabled look.
  final bool loading;
  final IconData? icon;

  /// Full width (default) or as wide as its content.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spinnerColor = switch (variant) {
      AppButtonVariant.primary => scheme.onPrimary,
      AppButtonVariant.tonal => scheme.onSecondaryContainer,
      AppButtonVariant.text => scheme.primary,
    };

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: spinnerColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.s2),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final VoidCallback? effectiveOnPressed = loading ? () {} : onPressed;
    final minimumSize = Size(expanded ? double.infinity : 0, AppSizes.minTouch);
    const shape = RoundedRectangleBorder(borderRadius: AppRadius.mdBorder);

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(minimumSize: minimumSize, shape: shape),
        child: content,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(minimumSize: minimumSize, shape: shape),
        child: content,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(minimumSize: minimumSize, shape: shape),
        child: content,
      ),
    };
  }
}
