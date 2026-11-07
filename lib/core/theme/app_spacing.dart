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

abstract final class AppRadius {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgBorder = BorderRadius.all(Radius.circular(lg));
}

abstract final class AppSizes {
  /// Minimum touch target (Material guideline).
  static const double minTouch = 48;
}
