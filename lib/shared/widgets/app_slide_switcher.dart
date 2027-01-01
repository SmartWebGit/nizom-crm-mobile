import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Swaps [child] when [value] changes, the way a page turns: the new one slides in from the side
/// it comes from and the old one slides out the other way, both fading. A bigger [value] (the next
/// month, a higher number) comes from the right ([Axis.horizontal]) or from below
/// ([Axis.vertical]); a smaller one from the left or from above.
///
/// Used by the calendar (months, years), the period stepper ("‹ November 2026 ›") and the number
/// of a stepper. "Remove animations" in the system swaps at once.
class AppSlideSwitcher<T extends Comparable<dynamic>> extends StatefulWidget {
  const AppSlideSwitcher({
    super.key,
    required this.value,
    required this.child,
    this.axis = Axis.horizontal,
    this.shift = 0.25,
    this.clip = false,
    this.group,
    this.alignment = Alignment.center,
  });

  /// What [child] shows; a new value starts the slide.
  final T value;
  final Widget child;
  final Axis axis;

  /// How far (share of the child's size) the children travel.
  final double shift;

  /// Cut the children at the edges (a full-width grid inside a sheet).
  final bool clip;

  /// What kind of [value] this is (the calendar's month or year). When it changes the children only
  /// cross-fade: a month and a year are not steps of one another.
  final Object? group;

  /// Where a narrower child sits while the two overlap (a right-aligned sum: [Alignment.centerRight]).
  final AlignmentGeometry alignment;

  @override
  State<AppSlideSwitcher<T>> createState() => _AppSlideSwitcherState<T>();
}

class _AppSlideSwitcherState<T extends Comparable<dynamic>>
    extends State<AppSlideSwitcher<T>> {
  /// 1: the new value is bigger (comes from the right / from below); -1: smaller; 0: another
  /// [AppSlideSwitcher.group], no slide.
  int _direction = 1;

  /// The way each leaving child goes, fixed when it leaves. Without it a second change while the
  /// first still plays (a step, then a jump back) would turn the first leaving child around.
  final Map<Key, int> _exits = {};

  /// How many leaving children are remembered; older ones are long gone from the screen.
  static const int _exitsKept = 6;

  static Key _keyOf(Object? group, Object? value) =>
      ValueKey<(Object?, Object?)>((group, value));

  @override
  void didUpdateWidget(AppSlideSwitcher<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        widget.group != oldWidget.group || widget.value != oldWidget.value;
    if (widget.group != oldWidget.group) {
      _direction = 0;
    } else if (widget.value != oldWidget.value) {
      _direction = widget.value.compareTo(oldWidget.value) >= 0 ? 1 : -1;
    }
    if (!changed) return;
    _exits.remove(_keyOf(widget.group, widget.value));
    _exits[_keyOf(oldWidget.group, oldWidget.value)] = -_direction;
    while (_exits.length > _exitsKept) {
      _exits.remove(_exits.keys.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The group is part of the key: a new group swaps the child even with an equal value.
    final key = _keyOf(widget.group, widget.value);
    final switcher = AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.base),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exitReverse,
      layoutBuilder: (current, previous) =>
          Stack(alignment: widget.alignment, children: [...previous, ?current]),
      // A new builder on every build: the leaving child is rebuilt with the latest direction.
      transitionBuilder: (child, animation) {
        final sign =
            (child.key == key
                ? _direction
                : (_exits[child.key] ?? -_direction)) *
            1.0;
        final from = widget.axis == Axis.horizontal
            ? Offset(sign * widget.shift, 0)
            : Offset(0, sign * widget.shift);
        // The leaving child is not read out twice by TalkBack.
        return ExcludeSemantics(
          excluding: child.key != key,
          child: FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: from,
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: KeyedSubtree(key: key, child: widget.child),
    );
    return widget.clip ? ClipRect(child: switcher) : switcher;
  }
}
