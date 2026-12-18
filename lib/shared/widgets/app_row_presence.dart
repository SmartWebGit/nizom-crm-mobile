import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Lets a row of a list come and go without the rows under it jumping: a new row (with
/// [appearing]) grows to its height while it fades in, a row that is going (with [leaving]) fades
/// out while its space closes, and then [onGone] is called so the list can drop it.
///
/// A row that is neither stands as it is. The widget tree is the same in every case, so a row that
/// starts to leave keeps its state (a half-typed field, a pressed key). "Remove animations" in the
/// system makes both instant. `PagedListView` wraps its rows in it when it knows how to tell one
/// row from another (`itemKey`).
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

  /// Grow and fade in once, when the row is first built.
  final bool appearing;

  /// Fade out and close the space; set it on a row that is already shown.
  final bool leaving;

  /// The row has closed and can be removed.
  final VoidCallback? onGone;

  /// The row has finished appearing.
  final VoidCallback? onAppeared;

  @override
  State<AppRowPresence> createState() => _AppRowPresenceState();
}

class _AppRowPresenceState extends State<AppRowPresence>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double> _animation = kAlwaysCompleteAnimation;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.leaving) {
      // Built for the first time already leaving (it was below the screen): nothing to close,
      // it only has to be dropped.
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
      // The row came back (a delete that was undone): open it again.
      _run(from: _controller?.value ?? 0, forward: true);
    }
  }

  void _run({required double from, required bool forward}) {
    if (AppMotion.reduced(context)) {
      // Nothing moves: report on the next frame, not while the list is being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        (forward ? widget.onAppeared : widget.onGone)?.call();
      });
      if (forward) return;
      _animation = kAlwaysDismissedAnimation;
      return;
    }
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: AppMotion.base,
    )..addStatusListener(_onStatus);
    _animation = CurvedAnimation(parent: controller, curve: AppMotion.curve);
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
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final t = _animation.value;
        // Always the same chain of widgets: swapping it in and out would rebuild the row.
        return ClipRect(
          clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: t,
            // Full width, as a list gives it: Align would let a narrow row shrink and centre.
            child: Opacity(
              opacity: t,
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        );
      },
    );
  }
}
