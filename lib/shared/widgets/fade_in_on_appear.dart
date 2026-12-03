import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Fades its child in once, the first time it is built (used by [AsyncBlock] when data comes).
class FadeInOnAppear extends StatefulWidget {
  const FadeInOnAppear({super.key, required this.child});

  final Widget child;

  @override
  State<FadeInOnAppear> createState() => _FadeInOnAppearState();
}

class _FadeInOnAppearState extends State<FadeInOnAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final duration = AppMotion.resolve(context, AppMotion.base);
    _controller.duration = duration;
    if (duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
