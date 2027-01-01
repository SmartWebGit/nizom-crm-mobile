import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Material 3 Emphasized horizontal slide + cross-fade for Android push/pop navigation.
///
/// Faster and cleaner than Material 2 `SharedAxisTransition`: incoming screens glide in by
/// [AppMotion.routeShift] dp with [AppMotion.enter] over [AppMotion.routeEnter] (270 ms), and pop
/// out over [AppMotion.routeExit] (215 ms). The previous route shifts gently back by
/// [AppMotion.routeSecondaryShift] dp without an expensive full-screen opacity layer.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.routeEnter;

  @override
  Duration get reverseTransitionDuration => AppMotion.routeExit;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        bool allowSnapshotting,
        Widget? child,
      ) => _SecondaryParallax(animation: secondaryAnimation, child: child);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final bounded = RepaintBoundary(child: child);
    return DualTransitionBuilder(
      animation: animation,
      forwardBuilder: (context, anim, child) =>
          _RouteEnter(animation: anim, child: child),
      reverseBuilder: (context, anim, child) =>
          _RouteExit(animation: anim, child: child),
      child: _SecondaryParallax(animation: secondaryAnimation, child: bounded),
    );
  }
}

class _RouteEnter extends StatelessWidget {
  const _RouteEnter({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget? child;

  static final Animatable<double> _fade = CurveTween(
    curve: const Interval(0.0, 0.65, curve: AppMotion.enter),
  );

  static final Animatable<double> _slide = Tween<double>(
    begin: AppMotion.routeShift,
    end: 0,
  ).chain(CurveTween(curve: AppMotion.enter));

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return FadeTransition(
      opacity: _fade.animate(animation),
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(dir * _slide.evaluate(animation), 0),
          child: child,
        ),
      ),
    );
  }
}

class _RouteExit extends StatelessWidget {
  const _RouteExit({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget? child;

  static final Animatable<double> _fade = Tween<double>(
    begin: 1,
    end: 0,
  ).chain(CurveTween(curve: const Interval(0.0, 0.85, curve: AppMotion.enter)));

  static final Animatable<double> _slide = Tween<double>(
    begin: 0,
    end: AppMotion.routeShift,
  ).chain(CurveTween(curve: AppMotion.enter));

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return FadeTransition(
      opacity: _fade.animate(animation),
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(dir * _slide.evaluate(animation), 0),
          child: child,
        ),
      ),
    );
  }
}

class _SecondaryParallax extends StatelessWidget {
  const _SecondaryParallax({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget? child;

  static final Animatable<double> _shift = Tween<double>(
    begin: 0,
    end: -AppMotion.routeSecondaryShift,
  ).chain(CurveTween(curve: AppMotion.standard));

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final dx = _shift.evaluate(animation);
        return Transform.translate(offset: Offset(dir * dx, 0), child: child);
      },
    );
  }
}
