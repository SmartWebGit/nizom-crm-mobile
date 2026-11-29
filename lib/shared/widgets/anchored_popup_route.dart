import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A transparent popup route whose content is placed next to [anchor] (popover, menu).
class AnchoredPopupRoute<T> extends PopupRoute<T> {
  AnchoredPopupRoute({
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
