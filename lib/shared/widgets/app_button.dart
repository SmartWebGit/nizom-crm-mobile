import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_toast.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// The looks of [AppButton] (DESIGN.md, "Компоненты"). Every one except [text] has a face and a
/// 3 px edge under it.
enum AppButtonVariant {
  /// Blue: the one main action of a screen.
  primary,

  /// Green: a positive bulk action ("The rest were present").
  success,

  /// Amber with dark text: confirms a change that throws something away (a warning dialog).
  warning,

  /// Red: an irreversible action, usually inside a confirmation dialog.
  danger,

  /// White with a border, blue label: an ordinary secondary action.
  outline,

  /// White with a pink border, red label: "Sign out", "Cancel the lesson".
  dangerOutline,

  /// Grey: the quiet half of a pair ("Back" next to the main action).
  secondary,

  /// A link without a face ("Forgot password?").
  text,
}

/// Height, corner and label of a size: [large] 54 is the main action of a screen, [medium] 46 an
/// ordinary one, [small] 32 a button inside a row (its tap area still grows to 44).
enum AppButtonSize {
  large(AppSizes.buttonLarge, AppRadius.lgBorder, AppSpacing.s4h, 20),
  medium(AppSizes.buttonMedium, AppRadius.mdBorder, AppSpacing.s4, 20),
  small(AppSizes.buttonSmall, AppRadius.smBorder, AppSpacing.s3, 16);

  const AppButtonSize(
    this.height,
    this.borderRadius,
    this.horizontalPadding,
    this.iconSize,
  );

  final double height;
  final BorderRadius borderRadius;
  final double horizontalPadding;
  final double iconSize;
}

/// The app's only button. A press moves its face down onto the edge and ticks the vibration motor
/// ([EdgePressable]). One [AppButtonVariant.primary] per screen.
///
/// - `onPressed == null`: disabled (grey face and edge).
/// - [loading]: a spinner instead of the label, taps ignored, width kept.
/// - [locked]: the centre's subscription is paused. Grey with a lock; a tap explains why in a toast
///   instead of doing nothing.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.locked = false,
    this.icon,
    this.expanded = true,
  });

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Shows a spinner instead of the label and ignores taps.
  final bool loading;

  /// Read-only mode of the centre: grey with a lock, a tap shows the reason.
  final bool locked;
  final IconData? icon;

  /// Full width (default) or as wide as its content.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    if (variant == AppButtonVariant.text) return _TextLink(button: this);

    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final disabled = onPressed == null || locked;

    final (Color face, Color edge, Color? border, Color foreground) = disabled
        ? (colors.disabledFill, colors.disabledEdge, null, colors.onDisabled)
        : switch (variant) {
            AppButtonVariant.primary => (
              colors.primaryFill,
              colors.primaryEdge,
              null,
              colors.onSuccess,
            ),
            AppButtonVariant.success => (
              colors.successFill,
              colors.successEdge,
              null,
              colors.onSuccess,
            ),
            AppButtonVariant.warning => (
              colors.warningFill,
              colors.warningEdge,
              null,
              colors.onWarning,
            ),
            AppButtonVariant.danger => (
              colors.errorFill,
              colors.errorEdge,
              null,
              colors.onSuccess,
            ),
            AppButtonVariant.outline => (
              colors.card,
              colors.border,
              colors.border,
              colors.primaryText,
            ),
            AppButtonVariant.dangerOutline => (
              colors.card,
              colors.dangerBorder,
              colors.dangerBorder,
              colors.errorText,
            ),
            AppButtonVariant.secondary => (
              colors.secondaryFill,
              colors.secondaryEdge,
              null,
              scheme.onSurface,
            ),
            AppButtonVariant.text => (
              Colors.transparent,
              Colors.transparent,
              null,
              colors.primaryText,
            ),
          };

    final VoidCallback? onTap = loading
        ? null
        : locked
        ? () =>
              ScaffoldMessenger.of(context)
                  .showWarning(context.l10n.subscriptionReadOnlyBanner)
        : onPressed;

    final face0 = _ButtonFace(
      button: this,
      foreground: foreground,
      leadingIcon: locked ? Icons.lock_outline_rounded : icon,
    );

    final pressable = EdgePressable(
      onTap: onTap,
      face: face,
      edge: edge,
      border: border,
      borderRadius: size.borderRadius,
      edgeHeight: AppSizes.edge,
      child: SizedBox(
        height: size.height,
        width: expanded ? double.infinity : null,
        child: face0,
      ),
    );

    // A small button keeps its look but gets a tap area of at least 44.
    final tapHeight = size.height + AppSizes.edge;
    if (tapHeight >= AppSizes.minTouch) return pressable;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
      child: Center(widthFactor: 1, heightFactor: 1, child: pressable),
    );
  }
}

/// Label (or spinner) and the optional icon, centered in the face.
class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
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

    final fade = AppMotion.resolve(context, AppMotion.base);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The label stays in the tree (invisible) while loading, so the button keeps its width.
          AnimatedOpacity(
            opacity: button.loading ? 0 : 1,
            duration: fade,
            curve: AppMotion.curve,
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
                  child: Text(
                    button.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: fade,
            switchInCurve: AppMotion.curve,
            switchOutCurve: AppMotion.curve,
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

/// [AppButtonVariant.text]: a plain link in the accent color, no face and no edge.
class _TextLink extends StatelessWidget {
  const _TextLink({required this.button});

  final AppButton button;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final size = button.size;
    final enabled = button.onPressed != null && !button.loading;
    return TextButton(
      onPressed: enabled ? button.onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: colors.primaryText,
        minimumSize: Size(
          button.expanded ? double.infinity : 0,
          size.height < AppSizes.minTouch ? AppSizes.minTouch : size.height,
        ),
        padding: EdgeInsets.symmetric(horizontal: size.horizontalPadding),
        shape: RoundedRectangleBorder(borderRadius: size.borderRadius),
        textStyle: switch (size) {
          AppButtonSize.large => textTheme.labelLarge,
          AppButtonSize.medium => textTheme.titleSmall,
          AppButtonSize.small => textTheme.labelMedium,
        },
      ),
      child: button.loading
          ? SizedBox(
              width: size.iconSize,
              height: size.iconSize,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.primaryText,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (button.icon != null) ...[
                  Icon(button.icon, size: size.iconSize),
                  const SizedBox(width: AppSpacing.s2),
                ],
                Flexible(
                  child: Text(
                    button.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
  }
}
