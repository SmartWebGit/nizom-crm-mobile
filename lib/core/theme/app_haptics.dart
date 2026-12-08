import 'package:flutter/services.dart';

/// The four vibrations of the app, as in the team guide (`nizom-docs/mobile/flutter/motion.dart`,
/// `NzHaptics`; DESIGN.md, "Движение, вибро и звук"). Shared widgets call them; screens use the widgets
/// (a button already gives its feedback) or, for a result, the toast helpers.
abstract final class AppHaptics {
  /// A short tick: choosing a status, a tab, a chip, a key, a stepper, "pulled far enough".
  static Future<void> tick() => HapticFeedback.selectionClick();

  /// A light press: the main (filled) button, opening a sheet, a menu or a popover.
  static Future<void> press() => HapticFeedback.lightImpact();

  /// Saved, the lesson is held: a firm pulse and a light one after it.
  static Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await Future<void>.delayed(_successGap);
    await HapticFeedback.lightImpact();
  }

  /// Cannot save, no rights: two heavy pulses (always with the shake and a toast).
  static Future<void> error() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(_errorGap);
    await HapticFeedback.heavyImpact();
  }

  static const _successGap = Duration(milliseconds: 60);
  static const _errorGap = Duration(milliseconds: 80);
}
