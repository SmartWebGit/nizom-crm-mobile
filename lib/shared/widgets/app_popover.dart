import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_colors.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Short details without leaving the screen (DESIGN.md, "AppPopover"): a white plate (radius 14,
/// 1 px border, soft shadow) with a little tail pointing at the widget of [anchorContext]. It sits
/// above the anchor, or below when there is no room. It pops in from 0.92 with a slight overshoot.
/// A tap outside closes it.
///
/// [builder] gets the popover's own context: close it with `Navigator.pop(context)`.
Future<T?> showAppPopover<T>(
  BuildContext anchorContext, {
  required WidgetBuilder builder,
}) {
  final box = anchorContext.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(anchorContext, rootNavigator: true);
  final overlayBox =
      navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor = Rect.fromPoints(
    box.localToGlobal(Offset.zero, ancestor: overlayBox),
    box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlayBox),
  );
  AppHaptics.tick();
  return navigator.push<T>(
    _AnchoredRoute<T>(
      anchor: anchor,
      reduced: AppMotion.reduced(anchorContext),
      barrierLabel: MaterialLocalizations.of(anchorContext)
          .modalBarrierDismissLabel,
      builder: (context) => _PopoverPlate(child: builder(context)),
      inset: AppSpacing.s2h,
    ),
  );
}

/// One "label — value" line of a popover ("Посещаемость — 96%").
class AppPopoverRow extends StatelessWidget {
  const AppPopoverRow({
    super.key,
    required this.label,
    required this.value,
    this.divider = true,
  });

  final String label;
  final String value;

  /// A thin line above the row (all rows but the first).
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.buttonSmall + 2),
      decoration: BoxDecoration(
        border: divider
            ? Border(top: BorderSide(color: scheme.outlineVariant))
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _PopoverPlate extends StatelessWidget {
  const _PopoverPlate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: colors.card,
      elevation: 12,
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s3,
          AppSpacing.s1h,
          AppSpacing.s3,
          AppSpacing.s3,
        ),
        child: child,
      ),
    );
  }
}

/// A transparent popup route whose content is placed next to [anchor] (popover, menu).
class _AnchoredRoute<T> extends PopupRoute<T> {
  _AnchoredRoute({
    required this.anchor,
    required this.reduced,
    required this.builder,
    required this.barrierLabel,
    required this.inset,
    this.alignEnd = false,
    this.width,
  });

  final Rect anchor;
  final bool reduced;
  final WidgetBuilder builder;
  final double inset;

  /// Align with the anchor's end edge instead of spanning its width (menus).
  final bool alignEnd;
  final double? width;

  @override
  final String? barrierLabel;

  @override
  Color? get barrierColor => Colors.transparent;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => reduced ? Duration.zero : AppMotion.pop;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return CustomSingleChildLayout(
      delegate: _AnchorLayout(
        anchor: anchor,
        padding: MediaQuery.paddingOf(context),
        inset: inset,
        alignEnd: alignEnd,
        width: width,
      ),
      child: builder(context),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
      child: ScaleTransition(
        alignment: Alignment.bottomCenter,
        scale: Tween(begin: AppMotion.popFrom, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: AppMotion.popCurve,
            reverseCurve: AppMotion.exitCurve,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _AnchorLayout extends SingleChildLayoutDelegate {
  _AnchorLayout({
    required this.anchor,
    required this.padding,
    required this.inset,
    required this.alignEnd,
    required this.width,
  });

  final Rect anchor;
  final EdgeInsets padding;
  final double inset;
  final bool alignEnd;
  final double? width;

  static const double _gap = 9;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final maxWidth = width ?? (anchor.width - inset * 2);
    return BoxConstraints(
      minWidth: 0,
      maxWidth: maxWidth.clamp(
        0,
        constraints.maxWidth - AppSpacing.screenH * 2,
      ),
      maxHeight: constraints.maxHeight - padding.vertical - AppSpacing.s4,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final x = alignEnd
        ? anchor.right - childSize.width
        : anchor.left + (anchor.width - childSize.width) / 2;
    final above = anchor.top - _gap - childSize.height;
    final y = above >= padding.top + AppSpacing.s2
        ? above
        : anchor.bottom + _gap;
    return Offset(
      x.clamp(
        AppSpacing.screenH,
        size.width - AppSpacing.screenH - childSize.width,
      ),
      y.clamp(padding.top, size.height - padding.bottom - childSize.height),
    );
  }

  @override
  bool shouldRelayout(_AnchorLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.padding != padding;
}

/// One action of [showAppMenu].
class AppMenuItem<T> {
  const AppMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.danger = false,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Red, below a thin line ("Cancel the lesson").
  final bool danger;
}

/// Actions by a long press on a row (DESIGN.md, "showAppMenu"): a plate like the popover, items
/// 42 high, a dangerous item red under a line. Returns the chosen value or `null`.
Future<T?> showAppMenu<T>(
  BuildContext anchorContext, {
  required List<AppMenuItem<T>> items,
}) {
  final box = anchorContext.findRenderObject()! as RenderBox;
  final navigator = Navigator.of(anchorContext, rootNavigator: true);
  final overlayBox =
      navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor = Rect.fromPoints(
    box.localToGlobal(Offset.zero, ancestor: overlayBox),
    box.localToGlobal(box.size.bottomRight(Offset.zero), ancestor: overlayBox),
  );
  return navigator.push<T>(
    _AnchoredRoute<T>(
      anchor: anchor,
      reduced: AppMotion.reduced(anchorContext),
      barrierLabel: MaterialLocalizations.of(anchorContext)
          .modalBarrierDismissLabel,
      inset: 0,
      alignEnd: true,
      width: 240,
      builder: (context) => _MenuPlate<T>(items: items),
    ),
  );
}

class _MenuPlate<T> extends StatelessWidget {
  const _MenuPlate({required this.items});

  final List<AppMenuItem<T>> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: colors.card,
      elevation: 12,
      shadowColor: colors.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgBorder,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in items) ...[
              if (item.danger) Divider(color: scheme.outlineVariant, height: 1),
              InkWell(
                borderRadius: AppRadius.avatarBorder,
                onTap: () {
                  AppHaptics.tick();
                  Navigator.of(context).pop(item.value);
                },
                child: SizedBox(
                  height: 42,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2h,
                    ),
                    child: Row(
                      children: [
                        if (item.icon != null) ...[
                          Icon(
                            item.icon,
                            size: 20,
                            color: item.danger
                                ? colors.errorText
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.s2h),
                        ],
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: item.danger
                                  ? colors.errorText
                                  : scheme.onSurface,
                              fontWeight: item.danger
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
