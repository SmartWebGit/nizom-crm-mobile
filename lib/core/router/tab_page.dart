import 'package:flutter/material.dart';
import 'package:nizom_crm_mobile/core/navigation/tab_direction.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// The motion of a switch between bottom-bar sections (`SectionStack`): the new section comes in from
/// its side of the bar ([TabDirection]) while fading in, the old one moves the other way while
/// fading out, like the plate of the bar under the finger.
class TabSlideTransition extends StatelessWidget {
  const TabSlideTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  /// The page coming in (0 → 1).
  final Animation<double> animation;

  /// The page going away under the next one (0 → 1).
  final Animation<double> secondaryAnimation;
  final Widget child;

  /// How far (dp) a page travels while it comes in or goes away.
  static const double shift = 30;

  /// The new page shows up once the old one has mostly faded, so the two do not mix.
  static const Curve _fadeIn = Interval(0.3, 1, curve: AppMotion.curve);
  static const Curve _fadeOut = Interval(0, 0.35, curve: AppMotion.curve);

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        final side = TabDirection.value * (rtl ? -1 : 1);
        final enter = AppMotion.curve.transform(animation.value);
        final leave = AppMotion.curve.transform(secondaryAnimation.value);
        final opacity =
            _fadeIn.transform(animation.value) *
            (1 - _fadeOut.transform(secondaryAnimation.value));
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(side * shift * ((1 - enter) - leave), 0),
            child: child,
          ),
        );
      },
    );
  }
}
