import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Builds a Material 3 Fade-Through route page for top-level context switches (splash -> auth ->
/// signed-in shell) and root utility overlays (search, notifications).
///
/// Respects system "Remove animations" directly in the route durations (`Duration.zero`) as well
/// as in the transition builder, so reduced motion never waits for an invisible timer.
CustomTransitionPage<T> appFadeThroughPage<T>({
  required BuildContext context,
  required LocalKey key,
  required Widget child,
}) {
  final reduced = AppMotion.reduced(context);
  return CustomTransitionPage<T>(
    key: key,
    child: child,
    transitionDuration: reduced ? Duration.zero : AppMotion.fadeThroughEnter,
    reverseTransitionDuration: reduced
        ? Duration.zero
        : AppMotion.fadeThroughExit,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.reduced(context)) return child;
      return DualTransitionBuilder(
        animation: animation,
        forwardBuilder: (context, anim, child) => FadeTransition(
          opacity: _enterFade.animate(anim),
          child: ScaleTransition(
            scale: _enterScale.animate(anim),
            child: child,
          ),
        ),
        reverseBuilder: (context, anim, child) => FadeTransition(
          opacity: _exitFade.animate(anim),
          child: ScaleTransition(scale: _exitScale.animate(anim), child: child),
        ),
        child: RepaintBoundary(child: child),
      );
    },
  );
}

final Animatable<double> _enterFade = CurveTween(
  curve: const Interval(0.0, 0.72, curve: AppMotion.enter),
);

final Animatable<double> _enterScale = Tween<double>(
  begin: AppMotion.fadeThroughScale,
  end: 1.0,
).chain(CurveTween(curve: AppMotion.enter));

final Animatable<double> _exitFade = Tween<double>(
  begin: 1.0,
  end: 0.0,
).chain(CurveTween(curve: AppMotion.enter));

final Animatable<double> _exitScale = Tween<double>(
  begin: 1.0,
  end: AppMotion.fadeThroughScale,
).chain(CurveTween(curve: AppMotion.enter));
