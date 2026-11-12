import 'package:flutter/widgets.dart';

/// Spacing on a 4 dp grid (same as the web's `--spacing: 0.25rem`).
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;

  /// Left/right padding of every screen.
  static const double screenH = 16;
}

/// Corner radii of the new design (DESIGN.md): buttons and fields use [md], cards and the FAB use
/// [lg], the hero card [xl], bottom sheets [sheet]. Chips, badges and attendance chips are pills
/// (`StadiumBorder`), not a radius.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double sheet = 24;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlBorder = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Fixed heights and touch targets (DESIGN.md).
abstract final class AppSizes {
  /// Minimum touch target (Material guideline).
  static const double minTouch = 48;

  /// Buttons: main action / secondary / dense (a button inside a list row).
  static const double buttonLarge = 52;
  static const double buttonMedium = 48;
  static const double buttonSmall = 40;

  /// Text field height.
  static const double field = 52;

  /// Filter chip height (extend the tap area to 48 with padding).
  static const double chip = 36;

  /// List row without a second line / with one.
  static const double row = 56;
  static const double rowTall = 64;
}
