import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/l10n/app_locales.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_button_face.dart';
import 'package:nizom_crm_mobile/shared/widgets/app_text_link.dart';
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

  /// A filled button is a main action: its tap gives the light press, the others a tick.
  bool get _filled => switch (variant) {
    AppButtonVariant.primary ||
    AppButtonVariant.success ||
    AppButtonVariant.warning ||
    AppButtonVariant.danger => true,
    AppButtonVariant.outline ||
    AppButtonVariant.dangerOutline ||
    AppButtonVariant.secondary ||
    AppButtonVariant.text => false,
  };

  @override
  Widget build(BuildContext context) {
    if (variant == AppButtonVariant.text) return AppTextLink(button: this);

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

    final face0 = AppButtonFace(
      button: this,
      foreground: foreground,
      leadingIcon: locked ? LucideIcons.lock : icon,
    );

    final pressable = EdgePressable(
      onTap: onTap,
      face: face,
      edge: edge,
      border: border,
      borderRadius: size.borderRadius,
      edgeHeight: AppSizes.edge,
      hapticOnTap: _filled ? AppHaptics.press : AppHaptics.tick,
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
