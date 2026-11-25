import 'package:flutter/material.dart';

/// Durations and curves of all UI motion. Only shared components animate; screens never do.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Curve curve = Curves.easeOutCubic;

  /// Switching bottom-bar tabs: a bit longer than [base], so the cross-fade reads as one move.
  static const Duration tab = Duration(milliseconds: 250);

  /// Leaving: starts slowly and speeds up, the mirror of [curve].
  static const Curve exitCurve = Curves.easeInCubic;

  /// Back-and-forth movement that returns to where it began (the "not accepted" shake).
  static const Curve shakeCurve = Curves.easeInOut;

  /// Entrance of a list: row `i` starts [stagger] later than row `i - 1`; only the first
  /// [staggerCount] rows cascade (the rest are already below the fold).
  static const Duration stagger = Duration(milliseconds: 45);
  static const int staggerCount = 6;

  /// How long the whole entrance of a list lasts: the last cascading row starts at
  /// `stagger * (staggerCount - 1)` and moves for [slow]. Rows built later (scrolled back into
  /// view, loaded with the next page) appear at once.
  static const Duration listEntrance = Duration(
    milliseconds: 300 + 45 * (staggerCount - 1),
  );

  /// How far (dp) an entering row travels up while it fades in.
  static const double enterShift = 12;

  /// Scale of a pressed button or tappable tile.
  static const double pressedScale = 0.97;

  /// The user turned animations off in system settings.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or zero when animations are turned off.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
