import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_haptics.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// A horizontal swipe anywhere on [child] moves to the next or previous section of the bottom bar
/// (DESIGN.md, "Нижнее меню"). While the finger pulls, the content follows it a little and
/// [progress] tells [AppNavBar] how far, so the plate of the bar slides along. Past
/// [commitShare] of the width the finger feels a tick: letting go there switches the section,
/// letting go earlier puts everything back. A quick flick switches too. Toward a section that does
/// not exist the content only gives a little, like rubber.
///
/// Scrollable rows inside [child] (tabs, KPI cards, the journal table) keep their own swipe: they
/// sit deeper and win the gesture. With [enabled] off the swipe is not caught at all (inner
/// screens, where a horizontal swipe means "back").
class SectionSwipe extends StatefulWidget {
  const SectionSwipe({
    super.key,
    required this.child,
    required this.onNext,
    required this.onPrevious,
    this.enabled = true,
    this.hasNext = true,
    this.hasPrevious = true,
    this.progress,
  });

  final Widget child;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final bool enabled;
  final bool hasNext;
  final bool hasPrevious;

  /// The drag as a share of the width: 0 at rest, toward 1 while the next section is pulled in,
  /// toward -1 for the previous one. Pass the same notifier to [AppNavBar.dragProgress].
  final ValueNotifier<double>? progress;

  /// Share of the width the finger has to travel to switch the section.
  static const double commitShare = 0.25;

  /// A flick faster than this (dp/s) switches the section at any distance.
  static const double commitVelocity = 600;

  /// How far the content follows the finger, as a share of the width at a full-width drag.
  static const double contentShare = 0.15;

  /// Toward a missing section the drag counts only this much.
  static const double edgeResistance = 0.2;

  @override
  State<SectionSwipe> createState() => _SectionSwipeState();
}

class _SectionSwipeState extends State<SectionSwipe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // At rest: without it the controller would start at its lower bound.
    value: 0,
    lowerBound: -1,
    upperBound: 1,
  )..addListener(_mirror);

  /// Distance (dp) the finger has travelled toward the next section.
  double _forward = 0;

  /// The finger is past [SectionSwipe.commitShare] toward a section that exists (and has ticked).
  bool _armed = false;

  void _mirror() => widget.progress?.value = _controller.value;

  /// A finger moving by +dx travels `dx * _sign` toward the next section.
  double get _sign => Directionality.of(context) == TextDirection.rtl ? 1 : -1;

  double get _width {
    final width = context.size?.width ?? 0;
    return width > 0 ? width : 1;
  }

  bool _exists(double direction) =>
      direction > 0 ? widget.hasNext : widget.hasPrevious;

  void _start(DragStartDetails details) {
    _controller.stop();
    _forward = _controller.value * _width;
    _armed = false;
  }

  void _update(DragUpdateDetails details) {
    _forward += (details.primaryDelta ?? 0) * _sign;
    final share = (_forward / _width).clamp(-1.0, 1.0);
    final exists = share != 0 && _exists(share);
    final armed = exists && share.abs() >= SectionSwipe.commitShare;
    if (armed && !_armed) AppHaptics.tick();
    _armed = armed;
    if (AppMotion.reduced(context)) return;
    _controller.value = exists ? share : share * SectionSwipe.edgeResistance;
  }

  void _end(DragEndDetails details) {
    final velocity = (details.primaryVelocity ?? 0) * _sign;
    final direction = _direction(_forward / _width, velocity);
    final commit = direction != 0 && _exists(direction);
    if (commit && !_armed) AppHaptics.tick();
    _settle(commit ? AppMotion.tab : AppMotion.base);
    if (!commit) return;
    direction > 0 ? widget.onNext() : widget.onPrevious();
  }

  /// +1 (next), -1 (previous) or 0 (stay) for a drag of [share] that ended at [velocity].
  static double _direction(double share, double velocity) {
    if (velocity.abs() >= SectionSwipe.commitVelocity) {
      // A flick back against a pulled drag cancels it rather than going the other way.
      final against = share.abs() > 0.05 && velocity.sign != share.sign;
      return against ? 0 : velocity.sign;
    }
    return share.abs() >= SectionSwipe.commitShare ? share.sign : 0;
  }

  void _cancel() => _settle(AppMotion.base);

  /// Lets go: the content and the plate glide back to rest.
  void _settle(Duration duration) {
    _forward = 0;
    _armed = false;
    _controller.animateTo(
      0,
      duration: AppMotion.resolve(context, duration),
      curve: AppMotion.curve,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    // The tree keeps one shape whether enabled or not, so the child (the navigator) keeps its state.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: enabled ? _start : null,
      onHorizontalDragUpdate: enabled ? _update : null,
      onHorizontalDragEnd: enabled ? _end : null,
      onHorizontalDragCancel: enabled ? _cancel : null,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) => FractionalTranslation(
          translation: Offset(
            _sign * _controller.value * SectionSwipe.contentShare,
            0,
          ),
          child: child,
        ),
      ),
    );
  }
}
