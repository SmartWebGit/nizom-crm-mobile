import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Entrance of a list row: fades in and rises a few dp, each row a little after the previous one.
/// Only the first [AppMotion.staggerCount] rows move (the rest are below the fold); with "remove
/// animations" on in the system, nothing moves. It plays once, when the row first appears.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.index, required this.child});

  /// Position of the row in the list; sets how late it starts.
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || index >= AppMotion.staggerCount) {
      return child;
    }
    final delay = AppMotion.stagger * index;
    final total =
        AppMotion.slow + AppMotion.stagger * (AppMotion.staggerCount - 1);
    final curve = Interval(
      delay.inMicroseconds / total.inMicroseconds,
      (delay + AppMotion.slow).inMicroseconds / total.inMicroseconds,
      curve: AppMotion.curve,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: curve,
      child: child,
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
