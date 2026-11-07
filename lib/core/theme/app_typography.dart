import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// Type scale. Names map to DESIGN.md: title, section, body, caption, metric.
abstract final class AppTypography {
  /// Not bundled yet: until the font files are in `assets/fonts/` and declared in pubspec.yaml,
  /// Flutter silently falls back to the platform font.
  static const String fontFamily = 'Manrope';

  static const TextTheme textTheme = TextTheme(
    // metric: numbers, sums, KPI
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    // title: screen title
    titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.5),
    // section: block title
    titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    // body
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    // caption (12 is the smallest size we use)
    bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
  );
}
