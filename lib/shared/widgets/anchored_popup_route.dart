import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// A transparent popup route placed next to [anchor] (popover, menu).
///
/// The entrance scales smoothly from the trigger's actual contact point (bottom edge when placed
/// above the anchor, top edge when placed below, horizontally aligned to the anchor) with a
/// refined micro-overshoot ([AppMotion.popCurve]) and exits faster along the same origin.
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

  CurvedAnimation? _fade;
  CurvedAnimation? _scale;

  @override
  final String? barrierLabel;

  @override
  Color? get barrierColor => Colors.transparent;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => reduced ? Duration.zero : AppMotion.pop;

  @override
  Duration get reverseTransitionDuration =>
      reduced ? Duration.zero : AppMotion.popExit;

  @override
  Animation<double> createAnimation() {
    final parent = super.createAnimation();
    _fade = CurvedAnimation(
      parent: parent,
      curve: const Interval(0.0, 0.72, curve: AppMotion.enter),
      reverseCurve: AppMotion.exitReverse,
    );
    _scale = CurvedAnimation(
      parent: parent,
      curve: AppMotion.popCurve,
      reverseCurve: AppMotion.exitReverse,
    );
    return parent;
  }

  @override
  void dispose() {
    _fade?.dispose();
    _scale?.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final child = RepaintBoundary(child: builder(context));
    final padding = MediaQuery.paddingOf(context);
    if (reduced || AppMotion.reduced(context)) {
      return _AnchoredPopupBox(
        anchor: anchor,
        padding: padding,
        inset: inset,
        alignEnd: alignEnd,
        width: width,
        scale: 1,
        child: child,
      );
    }
    final fade = _fade!;
    final scale = _scale!;
    return FadeTransition(
      opacity: fade,
      child: AnimatedBuilder(
        animation: scale,
        child: child,
        builder: (context, child) => _AnchoredPopupBox(
          anchor: anchor,
          padding: padding,
          inset: inset,
          alignEnd: alignEnd,
          width: width,
          scale: lerpDouble(AppMotion.popFrom, 1.0, scale.value)!,
          child: child!,
        ),
      ),
    );
  }
}

/// Positions the popup relative to [anchor] and applies [scale] around the exact point nearest the
/// trigger so menus and popovers grow naturally out of the tapped control.
class _AnchoredPopupBox extends SingleChildRenderObjectWidget {
  const _AnchoredPopupBox({
    required this.anchor,
    required this.padding,
    required this.inset,
    required this.alignEnd,
    required this.width,
    required this.scale,
    required super.child,
  });

  final Rect anchor;
  final EdgeInsets padding;
  final double inset;
  final bool alignEnd;
  final double? width;
  final double scale;

  @override
  _RenderAnchoredPopup createRenderObject(BuildContext context) =>
      _RenderAnchoredPopup(
        anchor: anchor,
        padding: padding,
        inset: inset,
        alignEnd: alignEnd,
        width: width,
        scale: scale,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAnchoredPopup renderObject,
  ) {
    renderObject
      ..anchor = anchor
      ..padding = padding
      ..inset = inset
      ..alignEnd = alignEnd
      ..width = width
      ..scale = scale
      ..textDirection = Directionality.of(context);
  }
}

class _RenderAnchoredPopup extends RenderShiftedBox {
  _RenderAnchoredPopup({
    required this._anchor,
    required this._padding,
    required this._inset,
    required this._alignEnd,
    required this._width,
    required this._scale,
    required this._textDirection,
  }) : super(null);

  static const double _gap = 9;

  Rect _anchor;
  EdgeInsets _padding;
  double _inset;
  bool _alignEnd;
  double? _width;
  double _scale;
  TextDirection _textDirection;

  Offset _pivot = Offset.zero;
  final LayerHandle<TransformLayer> _transformLayer =
      LayerHandle<TransformLayer>();

  set anchor(Rect value) {
    if (_anchor == value) return;
    _anchor = value;
    markNeedsLayout();
  }

  set padding(EdgeInsets value) {
    if (_padding == value) return;
    _padding = value;
    markNeedsLayout();
  }

  set inset(double value) {
    if (_inset == value) return;
    _inset = value;
    markNeedsLayout();
  }

  set alignEnd(bool value) {
    if (_alignEnd == value) return;
    _alignEnd = value;
    markNeedsLayout();
  }

  set width(double? value) {
    if (_width == value) return;
    _width = value;
    markNeedsLayout();
  }

  set scale(double value) {
    if (_scale == value) return;
    _scale = value;
    markNeedsPaint();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child;
    if (child == null) return;
    final maxWidth = _width ?? (_anchor.width - _inset * 2);
    child.layout(
      BoxConstraints(
        maxWidth: maxWidth.clamp(0, size.width - AppSpacing.screenH * 2),
        maxHeight: size.height - _padding.vertical - AppSpacing.s4,
      ),
      parentUsesSize: true,
    );
    final childSize = child.size;
    final rtl = _textDirection == TextDirection.rtl;
    final rawX = _alignEnd
        ? (rtl ? _anchor.left : _anchor.right - childSize.width)
        : _anchor.left + (_anchor.width - childSize.width) / 2;
    final above = _anchor.top - _gap - childSize.height;
    final placedAbove = above >= _padding.top + AppSpacing.s2;
    final rawY = placedAbove ? above : _anchor.bottom + _gap;
    final x = rawX.clamp(
      AppSpacing.screenH,
      size.width - AppSpacing.screenH - childSize.width,
    );
    final y = rawY.clamp(
      _padding.top,
      size.height - _padding.bottom - childSize.height,
    );
    (child.parentData! as BoxParentData).offset = Offset(x, y);
    _pivot = Offset(
      (_anchor.center.dx - x).clamp(0.0, childSize.width),
      placedAbove ? childSize.height : 0.0,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final childOffset = (child.parentData! as BoxParentData).offset;
    if (_scale == 1.0) {
      _transformLayer.layer = null;
      context.paintChild(child, offset + childOffset);
      return;
    }
    final origin = childOffset + _pivot;
    final matrix = Matrix4.identity()
      ..translateByDouble(origin.dx, origin.dy, 0, 1)
      ..scaleByDouble(_scale, _scale, 1, 1)
      ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
    _transformLayer.layer = context.pushTransform(
      needsCompositing,
      offset,
      matrix,
      (context, offset) => context.paintChild(child, offset + childOffset),
      oldLayer: _transformLayer.layer,
    );
  }

  @override
  void dispose() {
    _transformLayer.layer = null;
    super.dispose();
  }
}
