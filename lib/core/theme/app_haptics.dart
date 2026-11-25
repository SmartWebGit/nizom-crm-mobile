import 'package:flutter/services.dart';

/// The three vibrations of the app (DESIGN.md, "Движение и вибро"). Shared widgets call them;
/// screens use the widgets (a button already ticks) or, for a result, the toast helpers.
///
/// No timers inside (a delayed second pulse would outlive a test and the widget that asked for it),
/// so each kind is one platform pattern that already feels different from the others.
abstract final class AppHaptics {
  /// A short tick: a button press, choosing a status, a tab, a chip, "pulled far enough".
  static Future<void> tick() => HapticFeedback.selectionClick();

  /// Saved, the lesson is held: a firm, clear pulse.
  static Future<void> success() => HapticFeedback.mediumImpact();

  /// Cannot save: the long buzz (with the shake of the button).
  static Future<void> error() => HapticFeedback.vibrate();
}
