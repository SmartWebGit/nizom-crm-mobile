import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Shakes its child sideways when [AppShakeState.shake] is called: "this value was not accepted".
/// Skipped when the user turned animations off. Keep a `GlobalKey<AppShakeState>` to call it.
class AppShake extends StatefulWidget {
  const AppShake({super.key, required this.child});

  final Widget child;

  @override
  AppShakeState createState() => AppShakeState();
}

class AppShakeState extends State<AppShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );

  late final Animation<double> _offset = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 6.0, end: -2.0), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -2.0, end: 0.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: AppMotion.shakeCurve));

  void shake() {
    if (mounted && !AppMotion.reduced(context)) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) {
        final dx = _offset.value;
        if (dx == 0.0) return child!;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}
