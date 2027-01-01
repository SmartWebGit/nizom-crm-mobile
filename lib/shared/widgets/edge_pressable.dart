import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/core/theme/app_spacing.dart';

/// The base of everything tappable in the tactile kit (DESIGN.md, "Стиль"): a [face] with an
/// optional 1.5 px [border] and a darker [edge] strip under it. A press moves the face down onto
/// the edge in [AppMotion.press] (or [AppMotion.pressTile] for a thin edge) and gives a haptic tick.
///
/// The edge is part of the layout (the widget is [edgeHeight] taller than its face), so a list or a
/// card never clips it. `onTap == null` draws the face as given and ignores taps: the caller picks
/// the disabled colors.
///
/// With [repeatOnHold] (a stepper key) holding the key repeats [onTap] with a tick each time, faster
/// after a few steps ([AppMotion.holdRepeat]); the face stays down until the finger lets go.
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

  /// `null`: not pressable (no movement, no tick).
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color face;
  final Color edge;

  /// 1.5 px border of the face (rows, outline buttons). `null`: no border.
  final Color? border;
  final BorderRadius borderRadius;

  /// 3 for buttons ([AppSizes.edge]), 2 for rows and keys ([AppSizes.edgeTile]).
  final double edgeHeight;

  /// `false` for controls that give their own feedback (a stepper that ticks on value change).
  final bool haptic;

  /// Which vibration a tap gives: [AppHaptics.tick], or [AppHaptics.press] for a main button.
  final Future<void> Function() hapticOnTap;

  /// Announce as a button (rows that only open details are buttons too).
  final bool semanticsButton;

  /// For toggles (journal keys, segments): announced as selected / not selected.
  final bool? selected;

  /// Replaces the text inside for screen readers (an icon-only key).
  final String? semanticLabel;

  /// Holding repeats [onTap] (the "−" and "+" of a stepper).
  final bool repeatOnHold;

  /// Expands the tappable hit area inside the gesture detector without enlarging the visual face.
  final double? minTouchWidth;
  final double? minTouchHeight;

  @override
  State<EdgePressable> createState() => _EdgePressableState();
}

class _EdgePressableState extends State<EdgePressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: _duration,
  );

  /// The finger is still down: a quick tap plays the whole press before going back up.
  bool _down = false;

  /// The next step while a [EdgePressable.repeatOnHold] key is held.
  Timer? _repeat;
  int _repeated = 0;

  Duration get _duration => widget.edgeHeight >= AppSizes.edge
      ? AppMotion.press
      : AppMotion.pressTile;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  @override
  void didUpdateWidget(EdgePressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    _press.duration = _duration;
    if (widget.onTap == null) _stopRepeat();
    if (!_enabled && _press.value != 0) _press.value = 0;
  }

  @override
  void dispose() {
    _stopRepeat();
    _press.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _pressDown();

  void _pressDown() {
    _down = true;
    if (AppMotion.reduced(context)) {
      _press.value = 1;
    } else {
      _press.forward();
    }
  }

  /// The long press won: the tap is cancelled (no extra step when the finger lets go), the face
  /// goes back down and the steps begin.
  void _startRepeat(LongPressStartDetails _) {
    _pressDown();
    _repeated = 0;
    _repeatStep();
  }

  void _repeatStep() {
    if (!mounted || widget.onTap == null) {
      _stopRepeat();
      return;
    }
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

  void _release() {
    _down = false;
    if (!_enabled) {
      _press.value = 0;
      return;
    }
    if (AppMotion.reduced(context)) {
      _press.value = 0;
      return;
    }
    // Let a very quick tap still reach the bottom before it comes back up.
    _press.forward().whenCompleteOrCancel(() {
      if (!_down && mounted) _press.reverse();
    });
  }

  void _onTap() {
    if (widget.haptic) widget.hapticOnTap();
    widget.onTap?.call();
  }

  void _onLongPress() {
    _release();
    if (widget.haptic) AppHaptics.tick();
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final edgeHeight = widget.edgeHeight;
    final border = widget.border;

    final body = AnimatedBuilder(
      animation: _press,
      child: widget.child,
      builder: (context, child) {
        final t = AppMotion.pressCurve.transform(_press.value);
        final shift = edgeHeight * t;
        return Padding(
          padding: EdgeInsets.only(top: shift, bottom: edgeHeight - shift),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.face,
              borderRadius: widget.borderRadius,
              border: border == null
                  ? null
                  : Border.all(color: border, width: AppSizes.border),
              boxShadow: [
                if (edgeHeight - shift > 0)
                  BoxShadow(
                    color: widget.edge,
                    offset: Offset(0, edgeHeight - shift),
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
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
        onTapDown: _enabled ? _onTapDown : null,
        onTapUp: _enabled ? (_) => _release() : null,
        onTapCancel: _enabled ? _release : null,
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
