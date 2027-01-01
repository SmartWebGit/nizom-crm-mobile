import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';
import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';

/// Silky first-load entrance of a list row: fades in with GPU [FadeTransition] (no offscreen
/// `Opacity` saveLayer) and rises [AppMotion.enterShift] dp with decaying organic stagger gaps.
///
/// Only the first [AppMotion.staggerCount] rows cascade while the enclosing [ListEntrance] is
/// active; each row ticks only for its own short window instead of waiting for the entire list.
/// Under "Remove animations", nothing moves.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  bool? _animate;
  AnimationController? _controller;
  CurvedAnimation? _curved;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animate != null) return;
    final shouldAnimate =
        !AppMotion.reduced(context) &&
        widget.index < AppMotion.staggerCount &&
        ListEntrance.isPlaying(context);
    _animate = shouldAnimate;
    if (!shouldAnimate) return;

    final delay = AppMotion.staggerDelay(widget.index);
    final total = delay + AppMotion.entranceItem;
    final start = delay.inMicroseconds / total.inMicroseconds;
    final controller = _controller = AnimationController(
      vsync: this,
      duration: total,
    );
    _curved = CurvedAnimation(
      parent: controller,
      curve: Interval(start, 1.0, curve: AppMotion.enter),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _curved?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation = _curved;
    if (_animate != true || animation == null) return widget.child;

    return FadeTransition(
      opacity: animation,
      child: AnimatedBuilder(
        animation: animation,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, AppMotion.enterShift * (1 - animation.value)),
          child: child,
        ),
      ),
    );
  }
}
