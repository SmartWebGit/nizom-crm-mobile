import 'package:material_ui/material_ui.dart';

/// Durations and curves of all UI motion (DESIGN.md, "Движение, вибро и звук"). Values follow the team
/// guide (`nizom-docs/mobile/flutter/motion.dart`, `NzMotion`). Only shared components animate;
/// screens never do.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration base = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Curve curve = Curves.easeOutCubic;

  /// A button goes down onto its edge (3 px) and back.
  static const Duration press = Duration(milliseconds: 70);

  /// A row or a journal key goes down onto its edge (2 px) and back: as fast as a button.
  static const Duration pressTile = Duration(milliseconds: 70);

  /// Pressing: ease-out, like a key that stops at the bottom.
  static const Curve pressCurve = Curves.easeOut;

  /// A bottom sheet slides up.
  static const Duration sheet = Duration(milliseconds: 260);
  static const Curve sheetCurve = Cubic(0.22, 1, 0.36, 1);

  /// A dialog, popover or menu grows from [popFrom] with a slight overshoot (at most 1.08).
  static const Duration pop = Duration(milliseconds: 200);
  static const Curve popCurve = Cubic(0.2, 0.9, 0.3, 1.08);
  static const double popFrom = 0.92;

  /// A toast rises [toastShift] dp while fading in, stays fully visible for [toastHold], then
  /// fades out.
  static const Duration toastIn = Duration(milliseconds: 200);
  static const Duration toastOut = Duration(milliseconds: 250);
  static const Duration toastHold = Duration(milliseconds: 2000);
  static const double toastShift = 8;

  /// A tap older than this no longer says where the person is looking: the toast goes to the
  /// bottom instead of above the finger.
  static const Duration toastTapFresh = Duration(seconds: 4);

  /// The "not accepted" shake: through [shakeOffsets] (dp) in [shake].
  static const Duration shake = Duration(milliseconds: 260);
  static const List<double> shakeOffsets = [0, -5, 5, -3, 3, 0];

  /// Switch: the knob moves with a small overshoot, the track changes color.
  static const Duration knob = Duration(milliseconds: 220);
  static const Curve knobCurve = Cubic(0.2, 0.9, 0.3, 1.1);
  static const Duration track = Duration(milliseconds: 180);

  /// The plate of a bottom bar that is not tied to screens (the UI kit).
  static const Duration tab = Duration(milliseconds: 220);

  /// Sections of the bottom bar after the finger lets go or a tap: 95 % of the way in about 190 ms,
  /// without a bounce.
  static final SpringDescription sectionSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 625);

  /// Leaving: starts slowly and speeds up, the mirror of [curve].
  static const Curve exitCurve = Curves.easeInCubic;

  /// Back-and-forth movement that returns to where it began (the "not accepted" shake).
  static const Curve shakeCurve = Curves.easeInOut;

  /// One entering list row fades in and rises for [fade].
  static const Duration fade = Duration(milliseconds: 220);
  static const Curve fadeCurve = Curves.easeOut;

  /// Entrance of a list: row `i` starts [stagger] later than row `i - 1`; only the first
  /// [staggerCount] rows cascade (the rest are already below the fold).
  static const Duration stagger = Duration(milliseconds: 45);
  static const int staggerCount = 6;

  /// How long the whole entrance of a list lasts: the last cascading row starts at
  /// `stagger * (staggerCount - 1)` and moves for [fade]. Rows built later (scrolled back into
  /// view, loaded with the next page) appear at once.
  static const Duration listEntrance = Duration(
    milliseconds: 220 + 45 * (staggerCount - 1),
  );

  /// How far (dp) an entering row travels up while it fades in.
  static const double enterShift = 12;

  /// One beat of the skeleton pulse (dim -> full -> dim takes twice this).
  static const Duration skeletonPulse = Duration(milliseconds: 1000);

  /// Holding a stepper key repeats its step (after the long press, about half a second): every
  /// [holdRepeat], and every [holdRepeatFast] after [holdRepeatFastAfter] steps.
  static const Duration holdRepeat = Duration(milliseconds: 120);
  static const Duration holdRepeatFast = Duration(milliseconds: 60);
  static const int holdRepeatFastAfter = 8;

  /// Scale of a pressed tile that has no edge (a plain tappable area).
  static const double pressedScale = 0.97;

  /// The user turned animations off in system settings.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or zero when animations are turned off.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
