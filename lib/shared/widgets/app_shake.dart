import 'package:material_ui/material_ui.dart';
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
    duration: AppMotion.shake,
  );

  late final Animation<double> _offset = TweenSequence<double>([
    for (var i = 1; i < AppMotion.shakeOffsets.length; i++)
      TweenSequenceItem(
        tween: Tween(
          begin: AppMotion.shakeOffsets[i - 1],
          end: AppMotion.shakeOffsets[i],
        ),
        weight: 1,
      ),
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
      // Always the same Transform: swapping it in and out would rebuild the child from scratch and
      // a form field would lose the error text it just got.
      builder: (context, child) =>
          Transform.translate(offset: Offset(_offset.value, 0), child: child),
      child: widget.child,
    );
  }
}
