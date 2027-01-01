import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Where the sections of the bottom bar stand, in sections: 0 is the first one, 1.5 is halfway
/// between the second and the third. One number moves everything: the finger (`SectionDrag`), the
/// screens (`SectionPages`) and the plate of the bar (`AppNavBar`), so they cannot drift apart.
class SectionPosition {
  SectionPosition({
    required TickerProvider vsync,
    required int initial,
    this.onStill,
  }) : _target = initial,
       _controller = AnimationController.unbounded(
         vsync: vsync,
         value: initial.toDouble(),
       );

  final AnimationController _controller;
  int _target;

  /// Called when a glide got where it was going (not when a finger interrupted it).
  final VoidCallback? onStill;

  Animation<double> get animation => _controller;
  double get value => _controller.value;

  /// The section it stands at or is gliding to.
  int get target => _target;

  /// Stops a glide where it is: the finger takes over.
  void hold() => _controller.stop();

  void dragTo(double value) => _controller.value = value;

  /// Glides to [index] from wherever it is, going on at [velocity] (sections per second) or at the
  /// speed it already has.
  void glideTo(int index, {double? velocity, bool instant = false}) {
    final speed = velocity ?? (_controller.isAnimating ? _speed : 0.0);
    _target = index;
    final end = index.toDouble();
    if (instant || _controller.value == end) {
      _controller.stop();
      if (_controller.value != end) _controller.value = end;
      onStill?.call();
      return;
    }
    final from = _controller.value;
    // Never past the target: there is nothing (or a third section) behind it.
    final glide = ClampedSimulation(
      SpringSimulation(
        AppMotion.sectionSpring,
        from,
        end,
        speed,
        snapToEnd: true,
        tolerance: const Tolerance(distance: 0.0005, velocity: 0.02),
      ),
      xMin: math.min(from, end),
      xMax: math.max(from, end),
    );
    _controller
        .animateWith(glide)
        .orCancel
        .then((_) => onStill?.call(), onError: (_) {});
  }

  double get _speed => _controller.velocity;

  void dispose() => _controller.dispose();
}
