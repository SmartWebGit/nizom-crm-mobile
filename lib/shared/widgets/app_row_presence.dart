import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Lets a row of a list come and go without the rows under it jumping: a new row (with
/// [appearing]) grows to its height while it fades in, a row that is going (with [leaving]) fades
/// out faster while its space closes, and then [onGone] is called so the list can drop it.
///
/// Uses GPU [FadeTransition] (no offscreen `Opacity` layer) and keeps the widget tree shape
/// identical at rest so a row keeps its state.
class AppRowPresence extends StatefulWidget {
  const AppRowPresence({
    super.key,
    required this.child,
    this.appearing = false,
    this.leaving = false,
    this.onGone,
    this.onAppeared,
  });

  final Widget child;
  final bool appearing;
  final bool leaving;
  final VoidCallback? onGone;
  final VoidCallback? onAppeared;

  @override
  State<AppRowPresence> createState() => _AppRowPresenceState();
}

class _AppRowPresenceState extends State<AppRowPresence>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  CurvedAnimation? _curved;
  Animation<double> _animation = kAlwaysCompleteAnimation;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.leaving) {
      _animation = kAlwaysDismissedAnimation;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onGone?.call();
      });
    } else if (widget.appearing) {
      _run(from: 0, forward: true);
    }
  }

  @override
  void didUpdateWidget(AppRowPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving && !oldWidget.leaving) {
      _run(from: _controller?.value ?? 1, forward: false);
    } else if (!widget.leaving && oldWidget.leaving) {
      _run(from: _controller?.value ?? 0, forward: true);
    }
  }

  void _run({required double from, required bool forward}) {
    if (AppMotion.reduced(context)) {
      _controller?.stop();
      _animation = forward
          ? kAlwaysCompleteAnimation
          : kAlwaysDismissedAnimation;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        (forward ? widget.onAppeared : widget.onGone)?.call();
      });
      return;
    }
    var controller = _controller;
    if (controller == null) {
      controller = _controller = AnimationController(
        vsync: this,
        duration: AppMotion.base,
        reverseDuration: AppMotion.fast,
      )..addStatusListener(_onStatus);
      _curved = CurvedAnimation(
        parent: controller,
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exitReverse,
      );
      _animation = _curved!;
    }
    controller.value = from;
    if (forward) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onAppeared?.call();
    if (status == AnimationStatus.dismissed && widget.leaving) {
      widget.onGone?.call();
    }
  }

  @override
  void dispose() {
    _curved?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faded = FadeTransition(
      opacity: _animation,
      child: SizedBox(width: double.infinity, child: widget.child),
    );
    return AnimatedBuilder(
      animation: _animation,
      child: faded,
      builder: (context, child) {
        final t = _animation.value;
        return ClipRect(
          clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: t.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }
}
