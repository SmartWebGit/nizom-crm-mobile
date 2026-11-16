import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Shrinks [child] slightly while a finger is on it. It only listens to raw pointer events,
/// so it never competes with the child's own tap handling.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = AppMotion.pressedScale,
  });

  final Widget child;

  /// `false` for disabled controls: no feedback.
  final bool enabled;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  /// A finger that moved this far is scrolling, not tapping.
  static const double _moveSlop = 18;

  bool _pressed = false;
  int? _pointer;
  Offset? _origin;

  void _onDown(PointerEvent event) {
    if (!widget.enabled || _pointer != null) return;
    _pointer = event.pointer;
    _origin = event.position;
    setState(() => _pressed = true);
  }

  void _onMove(PointerEvent event) {
    if (event.pointer != _pointer || !_pressed) return;
    if ((event.position - _origin!).distance > _moveSlop) {
      setState(() => _pressed = false);
    }
  }

  void _onRelease(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _origin = null;
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onRelease,
      onPointerCancel: _onRelease,
      child: AnimatedScale(
        scale: widget.enabled && _pressed ? widget.pressedScale : 1,
        duration: AppMotion.resolve(context, AppMotion.fast),
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
