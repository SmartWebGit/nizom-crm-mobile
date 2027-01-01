import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Wraps a [PageTransitionsBuilder] so programmatic transitions are skipped when the user turned
/// animations off in system settings (`MediaQuery.disableAnimationsOf`).
///
/// Forwards [transitionDuration], [reverseTransitionDuration] and [delegatedTransition] from
/// [inner]. With [keepPopGesture] enabled (iOS), [inner] remains mounted so its native
/// `_CupertinoBackGestureDetector` keeps working while programmatic push/pop transitions skip
/// immediately.
class ReducedMotionPageTransitionsBuilder extends PageTransitionsBuilder {
  const ReducedMotionPageTransitionsBuilder(
    this.inner, {
    this.keepPopGesture = false,
  });

  final PageTransitionsBuilder inner;

  /// Keeps [inner] mounted under reduced motion so interactive swipe-back stays active on iOS.
  final bool keepPopGesture;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    final innerDelegated = inner.delegatedTransition;
    if (innerDelegated == null) return null;
    return (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      bool allowSnapshotting,
      Widget? child,
    ) {
      if (AppMotion.reduced(context)) {
        if (!keepPopGesture) return child ?? const SizedBox.shrink();
        final navigator = Navigator.maybeOf(context);
        return innerDelegated(
          context,
          _GestureOnlyAnimation(
            parent: animation,
            isGestureActive: () => navigator?.userGestureInProgress ?? false,
            restingValue: 1,
          ),
          _GestureOnlyAnimation(
            parent: secondaryAnimation,
            isGestureActive: () => navigator?.userGestureInProgress ?? false,
            restingValue: 0,
          ),
          allowSnapshotting,
          child,
        );
      }
      return innerDelegated(
        context,
        animation,
        secondaryAnimation,
        allowSnapshotting,
        child,
      );
    };
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (!AppMotion.reduced(context)) {
      return inner.buildTransitions(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    if (!keepPopGesture) return child;
    bool gestureActive() =>
        route.popGestureInProgress ||
        (route.navigator?.userGestureInProgress ?? false);
    return inner.buildTransitions(
      route,
      context,
      _GestureOnlyAnimation(
        parent: animation,
        isGestureActive: gestureActive,
        restingValue: 1,
      ),
      _GestureOnlyAnimation(
        parent: secondaryAnimation,
        isGestureActive: gestureActive,
        restingValue: 0,
      ),
      child,
    );
  }
}

/// Stateless forwarding [Animation] (no owned listeners, zero disposal needed) that stays at
/// [restingValue] during programmatic push/pop under reduced motion and tracks [parent] 1:1 while
/// an interactive pop gesture is active.
class _GestureOnlyAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _GestureOnlyAnimation({
    required this.parent,
    required this.isGestureActive,
    required this.restingValue,
  });

  @override
  final Animation<double> parent;
  final bool Function() isGestureActive;
  final double restingValue;

  @override
  double get value {
    if (isGestureActive()) return parent.value;
    if (restingValue == 1 && parent.status == AnimationStatus.reverse) return 0;
    return restingValue;
  }
}
