import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nizom_crm_mobile/core/theme/app_motion.dart';

/// Page of a bottom-bar tab (Home, Groups, Profile...). Switching tabs is a "fade through": the old
/// screen fades out, the new one fades in and grows slightly to full size. No sideways slide: tabs
/// are peers, not a step forward like a pushed screen. With "remove animations" on in the system,
/// the tab switches at once.
CustomTransitionPage<void> tabPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.tab,
    reverseTransitionDuration: AppMotion.tab,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.reduced(context)) return child;
      return FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        fillColor: Theme.of(context).colorScheme.surface,
        child: child,
      );
    },
  );
}
