import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Tactile press compression for flat interactive surfaces without an edge (`AppCard(onTap:)`,
/// `AttendanceChip`, `AppChoicePill`): compresses to [pressedScale] on tap-down in
/// [AppMotion.pressDown] and rebounds with [AppMotion.tactileSpring] on release.
class AppPressableScale extends StatefulWidget {
  const AppPressableScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = AppMotion.chipPressedScale,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  @override
  State<AppPressableScale> createState() => _AppPressableScaleState();
}

class _AppPressableScaleState extends State<AppPressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  bool _down = false;

  bool get _enabled => widget.onTap != null;

  @override
  void didUpdateWidget(AppPressableScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _press.value != 0) {
      _down = false;
      _press
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _pressDown(TapDownDetails _) {
    _down = true;
    if (AppMotion.reduced(context)) return;
    _press.animateTo(
      1,
      duration: AppMotion.pressDown,
      curve: AppMotion.pressDownCurve,
    );
  }

  void _springUp() {
    if (_down || !_enabled || !mounted || AppMotion.reduced(context)) return;
    _press.animateWith(
      AppMotion.spring(AppMotion.tactileSpring, from: _press.value, to: 0),
    );
  }

  void _cancel() {
    _down = false;
    if (!_enabled || AppMotion.reduced(context)) {
      _press
        ..stop()
        ..value = 0;
      return;
    }
    _springUp();
  }

  void _release() {
    _down = false;
    if (!_enabled || AppMotion.reduced(context)) {
      _press
        ..stop()
        ..value = 0;
      return;
    }
    final remaining = (1 - _press.value).clamp(0.0, 1.0);
    if (remaining <= 0.01) {
      _springUp();
      return;
    }
    final finishDuration = Duration(
      microseconds: (AppMotion.pressDown.inMicroseconds * remaining).round(),
    );
    _press
        .animateTo(1, duration: finishDuration, curve: AppMotion.pressDownCurve)
        .whenCompleteOrCancel(_springUp);
  }

  void _onTap() {
    if (widget.haptic) unawaited(AppHaptics.tick());
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    // Always keep Transform.scale mounted so child State is preserved across press and settle.
    final child = AnimatedBuilder(
      animation: _press,
      child: widget.child,
      builder: (context, child) {
        final scale = 1 - (1 - widget.pressedScale) * _press.value;
        return Transform.scale(scale: scale, child: child);
      },
    );
    if (!_enabled) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _pressDown,
      onTapUp: (_) => _release(),
      onTapCancel: _cancel,
      onTap: _onTap,
      child: child,
    );
  }
}
