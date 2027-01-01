import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The breathing pulse of a [SkeletonBox] outside a [SkeletonGroup]. Stops its ticker completely
/// when system animations are turned off.
class SkeletonStandalonePulse extends StatefulWidget {
  const SkeletonStandalonePulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonStandalonePulse> createState() => _StandalonePulseState();
}

class _StandalonePulseState extends State<SkeletonStandalonePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.skeletonPulse,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.skeletonCurve,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.5,
    end: 1.0,
  ).animate(_curved);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
