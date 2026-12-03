import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

import 'package:nizom_crm_mobile/shared/widgets/list_entrance.dart';

/// Entrance of a list row: fades in and rises a few dp, each row a little after the previous one.
/// Only the first [AppMotion.staggerCount] rows move (the rest are below the fold), and only while
/// the enclosing [ListEntrance] is playing: a row scrolled away and back appears at once. With
/// "remove animations" on in the system, nothing moves.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.index, required this.child});

  /// Position of the row in the list; sets how late it starts.
  final int index;
  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> {
  /// Decided once, when the row is first built, so the widget tree of the row never changes
  /// afterwards (a change would rebuild the row and lose its state).
  bool? _animate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate ??=
        !AppMotion.reduced(context) &&
        widget.index < AppMotion.staggerCount &&
        ListEntrance.isPlaying(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_animate != true) return widget.child;

    final delay = AppMotion.stagger * widget.index;
    const total = AppMotion.listEntrance;
    final curve = Interval(
      delay.inMicroseconds / total.inMicroseconds,
      (delay + AppMotion.fade).inMicroseconds / total.inMicroseconds,
      curve: AppMotion.fadeCurve,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: curve,
      child: widget.child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, AppMotion.enterShift * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
