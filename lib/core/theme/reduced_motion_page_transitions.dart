import 'package:material_ui/material_ui.dart';

import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Wraps a page transition so it is skipped when the user turned animations off in the system
/// settings: the new screen simply appears. Used for Android only; iOS keeps its native transition
/// because its swipe-back gesture lives inside it.
class ReducedMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const ReducedMotionPageTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;
    return inner.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
