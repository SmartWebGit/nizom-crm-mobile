import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// Base tactile surface of the kit (DESIGN.md, "Стиль"): [face] with optional 1.5 px [border]
/// and darker [edge] below. Presses down on GPU `Transform.translate` in [AppMotion.pressDown],
/// rebounds with [AppMotion.tactileSpring], and lazily blends state colors in [AppMotion.micro].
class EdgePressable extends StatefulWidget {
  const EdgePressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.face,
    required this.edge,
    this.onLongPress,
    this.border,
    this.borderRadius = AppRadius.mdBorder,
    this.edgeHeight = AppSizes.edgeTile,
    this.haptic = true,
    this.hapticOnTap = AppHaptics.tick,
    this.semanticsButton = true,
    this.selected,
    this.semanticLabel,
    this.repeatOnHold = false,
    this.minTouchWidth,
    this.minTouchHeight,
  }) : assert(
         !repeatOnHold || onLongPress == null,
         'A key that repeats on hold has no long press of its own',
       );

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color face;
  final Color edge;
  final Color? border;
  final BorderRadius borderRadius;
  final double edgeHeight;
  final bool haptic;
  final Future<void> Function() hapticOnTap;
  final bool semanticsButton;
  final bool? selected;
  final String? semanticLabel;
  final bool repeatOnHold;

  /// Expands the tappable hit area inside the gesture detector without enlarging the visual face.
  final double? minTouchWidth;
  final double? minTouchHeight;

  @override
  State<EdgePressable> createState() => _EdgePressableState();
}

class _EdgePressableState extends State<EdgePressable>
    with TickerProviderStateMixin {
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  AnimationController? _color;
  CurvedAnimation? _colorCurved;
  late Listenable _repaint = _press;
  late Color _fromFace = widget.face;
  late Color _fromEdge = widget.edge;
  late Color? _fromBorder = widget.border;
  bool _down = false;
  Timer? _repeat;
  int _repeated = 0;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _resetPress([double value = 0]) {
    _press
      ..stop()
      ..value = value;
  }

  @override
  void didUpdateWidget(EdgePressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) _stopRepeat();
    if (!_enabled && _press.value != 0) {
      _down = false;
      _resetPress();
    }
    if (widget.face != oldWidget.face ||
        widget.edge != oldWidget.edge ||
        widget.border != oldWidget.border) {
      _blendColors(oldWidget);
    }
  }

  void _blendColors(EdgePressable oldWidget) {
    if (AppMotion.reduced(context)) {
      _fromFace = widget.face;
      _fromEdge = widget.edge;
      _fromBorder = widget.border;
      _color?.value = 1;
      return;
    }
    final t = _colorCurved?.value ?? 1.0;
    _fromFace = Color.lerp(_fromFace, oldWidget.face, t)!;
    _fromEdge = Color.lerp(_fromEdge, oldWidget.edge, t)!;
    _fromBorder = Color.lerp(_fromBorder, oldWidget.border, t);
    final created = _color == null;
    final controller = _color ??= AnimationController(
      vsync: this,
      duration: AppMotion.micro,
    );
    _colorCurved ??= CurvedAnimation(
      parent: controller,
      curve: AppMotion.standard,
    );
    if (created) _repaint = Listenable.merge([_press, controller]);
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    _stopRepeat();
    _press.dispose();
    _colorCurved?.dispose();
    _color?.dispose();
    super.dispose();
  }

  void _pressDown() {
    _down = true;
    if (AppMotion.reduced(context)) return _resetPress(1);
    _press.animateTo(
      1,
      duration: AppMotion.pressDown,
      curve: AppMotion.pressDownCurve,
    );
  }

  void _startRepeat(LongPressStartDetails _) {
    _pressDown();
    _repeated = 0;
    _repeatStep();
  }

  void _repeatStep() {
    if (!mounted || widget.onTap == null) return _stopRepeat();
    _onTap();
    _repeated++;
    _repeat = Timer(
      _repeated < AppMotion.holdRepeatFastAfter
          ? AppMotion.holdRepeat
          : AppMotion.holdRepeatFast,
      _repeatStep,
    );
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  void _endRepeat() {
    _stopRepeat();
    _release();
  }

  void _springUp() {
    if (_down || !_enabled || !mounted || AppMotion.reduced(context)) return;
    _press.animateWith(
      AppMotion.spring(AppMotion.tactileSpring, from: _press.value, to: 0),
    );
  }

  void _cancel() {
    _down = false;
    if (!_enabled || AppMotion.reduced(context)) return _resetPress();
    _springUp();
  }

  void _release() {
    _down = false;
    if (!_enabled || AppMotion.reduced(context)) return _resetPress();
    final remaining = (1 - _press.value).clamp(0.0, 1.0);
    if (remaining <= 0.01) return _springUp();
    final finishDuration = Duration(
      microseconds: (AppMotion.pressDown.inMicroseconds * remaining).round(),
    );
    _press
        .animateTo(1, duration: finishDuration, curve: AppMotion.pressDownCurve)
        .whenCompleteOrCancel(_springUp);
  }

  void _onTap() {
    if (widget.haptic) unawaited(widget.hapticOnTap());
    widget.onTap?.call();
  }

  void _onLongPress() {
    _release();
    if (widget.haptic) unawaited(AppHaptics.tick());
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final edgeHeight = widget.edgeHeight;
    final body = Padding(
      padding: EdgeInsets.only(bottom: edgeHeight),
      child: AnimatedBuilder(
        animation: _repaint,
        child: widget.child,
        builder: (context, child) {
          final ct = _colorCurved?.value ?? 1.0;
          final face = ct >= 1
              ? widget.face
              : Color.lerp(_fromFace, widget.face, ct)!;
          final edge = ct >= 1
              ? widget.edge
              : Color.lerp(_fromEdge, widget.edge, ct)!;
          final border = ct >= 1
              ? widget.border
              : Color.lerp(_fromBorder, widget.border, ct);
          final shift = edgeHeight * _press.value;
          final visibleEdge = math.max(0.0, edgeHeight - shift);
          return Transform.translate(
            offset: Offset(0, shift),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: face,
                borderRadius: widget.borderRadius,
                border: border == null
                    ? null
                    : Border.all(color: border, width: AppSizes.border),
                boxShadow: [
                  if (visibleEdge > 0)
                    BoxShadow(color: edge, offset: Offset(0, visibleEdge)),
                ],
              ),
              child: child,
            ),
          );
        },
      ),
    );

    final hitChild =
        widget.minTouchWidth != null || widget.minTouchHeight != null
        ? ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widget.minTouchWidth ?? 0,
              minHeight: widget.minTouchHeight ?? 0,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: body),
          )
        : body;

    return Semantics(
      button: widget.semanticsButton && _enabled,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _pressDown() : null,
        onTapUp: _enabled ? (_) => _release() : null,
        onTapCancel: _enabled ? _cancel : null,
        onTap: widget.onTap == null ? null : _onTap,
        onLongPress: widget.onLongPress == null ? null : _onLongPress,
        onLongPressStart: widget.repeatOnHold && widget.onTap != null
            ? _startRepeat
            : null,
        onLongPressEnd: widget.repeatOnHold && _enabled
            ? (_) => _endRepeat()
            : null,
        onLongPressCancel: widget.repeatOnHold && _enabled ? _endRepeat : null,
        child: hitChild,
      ),
    );
  }
}
