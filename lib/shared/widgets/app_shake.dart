import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Shakes its child sideways when [AppShakeState.shake] is called: "this value was not accepted".
///
/// Uses a lazily created controller (zero idle tickers on untouched form fields) and a damped
/// sinusoidal curve so the first impulse fires immediately on the haptic/sound frame and decays
/// smoothly to rest. Skipped when the user turned animations off.
class AppShake extends StatefulWidget {
  const AppShake({super.key, required this.child});

  final Widget child;

  @override
  AppShakeState createState() => AppShakeState();
}

class AppShakeState extends State<AppShake>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  void shake() {
    if (!mounted || AppMotion.reduced(context)) return;
    final created = _controller == null;
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: AppMotion.shake,
    );
    if (created) setState(() {});
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  double get _dx {
    final controller = _controller;
    if (controller == null || !controller.isAnimating) return 0;
    final t = controller.value;
    // Immediate impulse synced with the error haptic, decaying cleanly to zero.
    return math.sin(t * 3 * math.pi) * (1 - t) * AppMotion.shakeAmplitude;
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return AnimatedBuilder(
      animation: controller ?? kAlwaysDismissedAnimation,
      // Always keep the same Transform wrapper so the child form field never loses its state.
      builder: (context, child) =>
          Transform.translate(offset: Offset(_dx, 0), child: child),
      child: widget.child,
    );
  }
}
