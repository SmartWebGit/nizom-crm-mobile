import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';
import 'package:nizom_crm_mobile/shared/widgets/count_badge.dart';
import 'package:nizom_crm_mobile/shared/widgets/edge_pressable.dart';

/// Looks of [AppIconButton] (DESIGN.md, "Компоненты").
enum AppIconButtonVariant {
  /// 44, blue face, white icon, 3 px edge: the main square action ("+").
  primary,

  /// 40, white with a border and a 2 px edge: back, "more", the bell.
  outline,

  /// 34, grey, 2 px edge, muted icon: close a sheet.
  secondary,
}

/// A square button with one icon and a tactile edge. [tooltip] is required: it is what a screen
/// reader says. [badge] puts a red counter on the corner (unread notifications).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onLongPress,
    this.variant = AppIconButtonVariant.outline,
    this.badge = 0,
    this.size,
    this.loading = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// More steps behind the button (the menu of a phone number). It takes the place of the hint a
  /// long press shows otherwise.
  final VoidCallback? onLongPress;
  final AppIconButtonVariant variant;
  final int badge;

  /// Overrides the side of the face (rarely needed: the bell in a header is 44).
  final double? size;

  /// A spinner instead of the icon, taps ignored (the file behind the button is on its way).
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final enabled = onPressed != null;

    final (
      double side,
      Color face,
      Color edge,
      Color? border,
      Color iconColor,
      double edgeHeight,
      BorderRadius radius,
    ) = switch (variant) {
      AppIconButtonVariant.primary => (
        AppSizes.iconButton,
        enabled ? colors.primaryFill : colors.disabledFill,
        enabled ? colors.primaryEdge : colors.disabledEdge,
        null,
        enabled ? colors.onSuccess : colors.onDisabled,
        AppSizes.edge,
        AppRadius.mdBorder,
      ),
      AppIconButtonVariant.outline => (
        AppSizes.iconButtonMedium,
        colors.card,
        colors.border,
        colors.border,
        enabled ? scheme.onSurface : scheme.onSurfaceVariant,
        AppSizes.edgeTile,
        AppRadius.mdBorder,
      ),
      AppIconButtonVariant.secondary => (
        AppSizes.iconButtonSmall,
        colors.secondaryFill,
        colors.secondaryEdge,
        null,
        scheme.onSurfaceVariant,
        AppSizes.edgeTile,
        AppRadius.avatarBorder,
      ),
    };
    final dimension = size ?? side;

    // Expand the gesture hit area to 44x44 inside EdgePressable so edges are genuinely tappable.
    final expandTouch = dimension + edgeHeight < AppSizes.minTouch;
    final button = Tooltip(
      message: tooltip,
      triggerMode: onLongPress == null ? null : TooltipTriggerMode.manual,
      child: EdgePressable(
        onTap: loading ? null : onPressed,
        onLongPress: loading ? null : onLongPress,
        face: face,
        edge: edge,
        border: border,
        borderRadius: radius,
        edgeHeight: edgeHeight,
        semanticLabel: tooltip,
        minTouchWidth: expandTouch ? AppSizes.minTouch : null,
        minTouchHeight: expandTouch ? AppSizes.minTouch : null,
        child: SizedBox.square(
          dimension: dimension,
          child: AnimatedSwitcher(
            duration: AppMotion.resolve(context, AppMotion.micro),
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exitReverse,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
                child: child,
              ),
            ),
            child: loading
                ? Center(
                    key: const ValueKey('loading'),
                    child: SizedBox.square(
                      dimension: dimension * 0.5,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: iconColor,
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    key: ValueKey(icon),
                    color: iconColor,
                    size: dimension * 0.5,
                  ),
          ),
        ),
      ),
    );

    if (badge <= 0) return button;
    final inset = expandTouch ? (AppSizes.minTouch - dimension) / 2 : 0.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: -AppSpacing.s1h + inset,
          right: -AppSpacing.s2 + inset,
          child: CountBadge(count: badge),
        ),
      ],
    );
  }
}
