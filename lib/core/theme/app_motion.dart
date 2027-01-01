import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Motion tokens, curves, springs and helpers of Nizom CRM Mobile (DESIGN.md, "Движение, вибро и
/// звук").
///
/// Hybrid CRM Motion:
/// - Navigation, state swaps and step flows use Material 3 Emphasized curves with comfortable,
///   silky timings that never block user input (every motion is interruptible).
/// - Tactile presses, badges, segmented thumbs, sheets and section swipes use lively, well-damped
///   spring physics synced with [AppHaptics] and `AppSounds`.
///
/// Only `lib/core/` and `lib/shared/widgets/` read these values; screens never animate directly.
abstract final class AppMotion {
  // ── Durations ─────────────────────────────────────────────────────────────

  static const Duration instant = Duration.zero;

  /// A tactile button, row or card presses down onto its edge or scale.
  static const Duration pressDown = Duration(milliseconds: 70);

  /// Fast micro-transitions: key/badge colors, focus ring, icon swaps.
  static const Duration micro = Duration(milliseconds: 150);

  /// Quick exits and compact in-place switches.
  static const Duration fast = Duration(milliseconds: 180);

  /// Default silky rhythm: state cross-fades, reveals, step flows, pickers.
  static const Duration base = Duration(milliseconds: 230);

  /// Dialog, popover and menu enter / exit.
  static const Duration pop = Duration(milliseconds: 230);
  static const Duration popExit = Duration(milliseconds: 170);

  /// Android hierarchical route push / pop (M3 Emphasized).
  static const Duration routeEnter = Duration(milliseconds: 270);
  static const Duration routeExit = Duration(milliseconds: 215);

  /// Top-level context switch (splash, auth, search, notifications).
  static const Duration fadeThroughEnter = Duration(milliseconds: 240);
  static const Duration fadeThroughExit = Duration(milliseconds: 180);

  /// Bottom sheet slide enter / exit.
  static const Duration sheetEnter = Duration(milliseconds: 300);
  static const Duration sheetExit = Duration(milliseconds: 230);

  /// Toast enter, exit, hold and tap-anchor freshness.
  static const Duration toastIn = Duration(milliseconds: 220);
  static const Duration toastOut = Duration(milliseconds: 170);
  static const Duration toastHold = Duration(milliseconds: 2000);
  static const Duration toastTapFresh = Duration(seconds: 4);

  /// "Not accepted" damped horizontal shake of an invalid field.
  static const Duration shake = Duration(milliseconds: 260);

  /// Programmatic scroll (`scrollToWidget`, form error `ensureVisible`).
  static const Duration scroll = Duration(milliseconds: 300);

  /// First-load list entrance: one row fades + rises smoothly; up to [staggerCount] rows cascade
  /// with gentle decaying gaps (non-blocking, first load only).
  static const Duration entranceItem = Duration(milliseconds: 240);
  static const Duration stagger = Duration(milliseconds: 28);
  static const int staggerCount = 6;
  static const List<int> _staggerOffsetsMs = [0, 28, 54, 78, 98, 114];

  /// Whole window during which initial list rows cascade on first mount.
  static const Duration listEntrance = Duration(milliseconds: 360);

  /// One half-cycle of the skeleton breath (dim -> full -> dim takes twice this).
  static const Duration skeletonPulse = Duration(milliseconds: 1000);

  /// Holding a stepper key repeats its step: every [holdRepeat], then [holdRepeatFast] after
  /// [holdRepeatFastAfter] steps (input timer, not an animation duration).
  static const Duration holdRepeat = Duration(milliseconds: 120);
  static const Duration holdRepeatFast = Duration(milliseconds: 60);
  static const int holdRepeatFastAfter = 8;

  // ── Curves ────────────────────────────────────────────────────────────────

  /// Primary M3 Emphasized enter curve: rapid, responsive start with a long silky deceleration.
  static const Curve enter = Easing.emphasizedDecelerate;

  /// On-screen movement and morphing (progress bars, color blends, scroll).
  static const Curve standard = Easing.standard;

  /// Tactile press down onto the key's bottom edge.
  static const Curve pressDownCurve = Curves.easeOutCubic;

  /// Dialog, popover, menu and badge entrance: refined micro-overshoot (~1.027 peak, never
  /// cartoonish) that keeps overlays feeling crisp and alive.
  static const Curve popCurve = Cubic(0.16, 1.0, 0.30, 1.09);

  /// For `CurvedAnimation.reverseCurve` and `AnimatedSwitcher.switchOutCurve`:
  /// Flutter evaluates `reverseCurve` directly as `t` runs `1 -> 0`, so passing an accelerate
  /// curve produces a fast, responsive exit start and a smooth settle to 0.
  static const Curve exitReverse = Easing.emphasizedAccelerate;

  /// Smooth breathing pulse of skeleton placeholders.
  static const Curve skeletonCurve = Curves.easeInOutSine;

  // ── Springs ───────────────────────────────────────────────────────────────

  /// Tactile rebound of buttons, rows, keys and pressable cards: lively and buoyant (~2% settle
  /// elasticity) in harmony with haptics and key sounds.
  static final SpringDescription tactileSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 950, ratio: 0.78);

  /// Segmented control thumb, badges and compact interactive controls: silky with light buoyancy.
  static final SpringDescription controlSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 680, ratio: 0.80);

  /// Bottom-bar sections after a tap or swipe release: critically damped (no bounce, so a third
  /// section never peeks in).
  static final SpringDescription sectionSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 580);

  // ── Motion Geometry ───────────────────────────────────────────────────────

  /// Starting scale of dialogs, popovers and menus.
  static const double popFrom = 0.93;

  /// Starting scale of a fade-through screen transition.
  static const double fadeThroughScale = 0.97;

  /// Subtle press compression for flat tappable cards (`AppCard(onTap:)`).
  static const double cardPressedScale = 0.985;

  /// Subtle press compression for flat tappable chips (`AttendanceChip`).
  static const double chipPressedScale = 0.97;

  /// Vertical rise (dp) of an entering toast.
  static const double toastShift = 8;

  /// Horizontal travel (dp) of an incoming Android route, and secondary parallax shift behind it.
  static const double routeShift = 26;
  static const double routeSecondaryShift = 14;

  /// Fractional width travel of a multi-step flow (`AppStepSwitcher`).
  static const double stepShift = 0.05;

  /// Vertical rise (dp) of an entering list row (`FadeSlideIn`).
  static const double enterShift = 11;

  /// Peak horizontal amplitude (dp) of the damped validation shake (`AppShake`).
  static const double shakeAmplitude = 5;

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Whether the user enabled "Remove animations" in system settings.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or [Duration.zero] when animations are turned off.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// Decaying entrance delay for row [index] (`0..staggerCount - 1`): organic wave without a
  /// mechanical metronome.
  static Duration staggerDelay(int index) {
    if (index <= 0) return Duration.zero;
    if (index >= _staggerOffsetsMs.length) {
      return Duration(milliseconds: _staggerOffsetsMs.last);
    }
    return Duration(milliseconds: _staggerOffsetsMs[index]);
  }

  /// Creates a [SpringSimulation] with consistent settling tolerances and snap-to-end.
  static SpringSimulation spring(
    SpringDescription description, {
    required double from,
    required double to,
    double velocity = 0,
    Tolerance tolerance = const Tolerance(distance: 0.0005, velocity: 0.02),
  }) => SpringSimulation(
    description,
    from,
    to,
    velocity,
    snapToEnd: true,
    tolerance: tolerance,
  );
}
