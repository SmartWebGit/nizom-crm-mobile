import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Swaps one hierarchy level of a picker for another (calendar days, months and years) using a
/// directional Material 3 Shared Axis Z zoom: drilling out zooms slightly up from `0.93`, drilling
/// back in settles softly down from `1.04`.
class AppZoomSwitcher extends StatefulWidget {
  const AppZoomSwitcher({
    super.key,
    required this.state,
    required this.child,
    this.depth,
  });

  final Object state;
  final Widget child;

  /// Optional hierarchy depth (`days: 0`, `months: 1`, `years: 2`) to pick zoom-in vs zoom-out.
  final int? depth;

  @override
  State<AppZoomSwitcher> createState() => _AppZoomSwitcherState();
}

class _AppZoomSwitcherState extends State<AppZoomSwitcher> {
  /// `true` when moving deeper (e.g. years -> months -> days); `false` when zooming out.
  bool _drillingIn = false;

  /// Exit scale captured per leaving level so rapid back-and-forth never flips an outgoing layer.
  final Map<Key?, double> _exits = {};
  static const int _exitsKept = 4;

  @override
  void didUpdateWidget(AppZoomSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == oldWidget.state) return;
    final prev = oldWidget.depth;
    final next = widget.depth;
    if (prev != null && next != null && prev != next) {
      _drillingIn = next < prev;
    }
    final nextKey = ValueKey(widget.state);
    final prevKey = ValueKey(oldWidget.state);
    _exits.remove(nextKey);
    _exits[prevKey] = _drillingIn ? AppMotion.popFrom : 1.04;
    while (_exits.length > _exitsKept) {
      _exits.remove(_exits.keys.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final currentKey = ValueKey(widget.state);

    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : AppMotion.base,
      reverseDuration: reduced ? Duration.zero : AppMotion.fast,
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exitReverse,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        if (reduced) return child;
        final isIncoming = child.key == currentKey;
        final beginScale = isIncoming
            ? (_drillingIn ? 1.04 : AppMotion.popFrom)
            : (_exits[child.key] ?? (_drillingIn ? AppMotion.popFrom : 1.04));
        return ExcludeSemantics(
          excluding: !isIncoming,
          child: IgnorePointer(
            ignoring: !isIncoming,
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: beginScale,
                  end: 1,
                ).animate(animation),
                child: child,
              ),
            ),
          ),
        );
      },
      child: KeyedSubtree(key: currentKey, child: widget.child),
    );
  }
}
