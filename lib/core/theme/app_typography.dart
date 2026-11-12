import 'package:flutter/material.dart';

/// Type scale of the new design (DESIGN.md, "Типографика"). Material role → design name:
///
/// | Role | Design name | Size / line / weight |
/// |---|---|---|
/// | titleLarge | title | 28 / 34 / 700 |
/// | headlineMedium | greeting | 26 / 32 / 700 |
/// | titleMedium | section | 17 / 24 / 700 |
/// | titleSmall | h3 | 15 / 20 / 600 |
/// | bodyLarge | field value | 16 / 22 / 400 |
/// | bodyMedium | body | 15 / 22 / 400 |
/// | bodySmall | sub (captions under a title) | 13 / 18 / 400 |
/// | headlineSmall | metric (numbers, sums) | 24 / 28 / 700, tabular |
/// | labelLarge | chip, button label | 14 / 20 / 600 |
/// | labelMedium, labelSmall | caption, badge, nav label | 12 / 16 / 600 |
///
/// 12 is the smallest size the app uses.
abstract final class AppTypography {
  /// Onest: has all Tajik letters (ӣ ӯ қ ғ ҳ ҷ) and tabular figures. Files are in `assets/fonts/`
  /// and declared in pubspec.yaml. Manrope from the web has no Tajik letters.
  static const String fontFamily = 'Onest';

  static const TextTheme textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontSize: 26,
      height: 32 / 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.52,
    ),
    // metric: numbers, sums, KPI. Tabular figures keep digits aligned in columns.
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 28 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.24,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    // title: screen title
    titleLarge: TextStyle(
      fontSize: 28,
      height: 34 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.56,
    ),
    // section: block title
    titleMedium: TextStyle(
      fontSize: 17,
      height: 24 / 17,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.17,
    ),
    // h3: row titles, lesson names
    titleSmall: TextStyle(
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w400,
    ),
    // body
    bodyMedium: TextStyle(
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w400,
    ),
    // sub: captions under a title (use onSurfaceVariant for the color)
    bodySmall: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
    ),
    // caption / badge (12 is the smallest size we use)
    labelMedium: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
    ),
  );
}
